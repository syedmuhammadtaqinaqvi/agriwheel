import { useCallback, useEffect, useMemo, useState } from 'react';
import { Link, useSearchParams } from 'react-router-dom';

import { ConfirmDialog } from '../components/ConfirmDialog';
import { EmptyState } from '../components/EmptyState';
import { ImageThumb } from '../components/ImageThumb';
import { ListingEditorModal } from '../components/ListingEditorModal';
import { ListingMarketNav } from '../components/ListingMarketNav';
import { Loading } from '../components/Loading';
import { ALL_CATEGORIES_FILTER, MACHINERY_CATEGORIES, normalizeMachineryCategory } from '../lib/machineryCategories';
import { formatListingPrice, listingTypeOf } from '../lib/listingType';
import { hasListingTypeColumn, listingsSelectColumns } from '../lib/listingsSchema';
import { supabase } from '../lib/supabase';
import type { ListingRow } from '../lib/types';

export type ListingsPageMode = 'all' | 'sale' | 'rent';

type ListingsPageProps = {
  mode?: ListingsPageMode;
};

export function ListingsPage({ mode = 'all' }: ListingsPageProps) {
  const [params] = useSearchParams();
  const sellerFilter = params.get('seller') ?? '';
  const [rows, setRows] = useState<ListingRow[]>([]);
  const [error, setError] = useState<string | null>(null);
  const [busyId, setBusyId] = useState<string | null>(null);
  const [loading, setLoading] = useState(true);
  const [statusFilter, setStatusFilter] = useState<'all' | 'active' | 'sold'>('all');
  const [featuredOnly, setFeaturedOnly] = useState(false);
  const typeParam = params.get('type');
  const initialType: 'all' | 'sale' | 'rent' =
    mode === 'rent' ? 'rent' : mode === 'sale' ? 'sale' : typeParam === 'rent' || typeParam === 'sale' ? typeParam : 'all';
  const [typeFilter, setTypeFilter] = useState<'all' | 'sale' | 'rent'>(initialType);
  const lockType = mode !== 'all';
  const [categoryFilter, setCategoryFilter] = useState<string>(ALL_CATEGORIES_FILTER);
  const [cityFilter, setCityFilter] = useState('');
  const [deleteId, setDeleteId] = useState<string | null>(null);
  const [editRow, setEditRow] = useState<ListingRow | null | 'new'>(null);
  const [dbHasListingType, setDbHasListingType] = useState(true);

  const load = useCallback(async () => {
    setLoading(true);
    setError(null);
    try {
      const hasType = await hasListingTypeColumn();
      setDbHasListingType(hasType);

      let query = supabase
        .from('listings')
        .select(listingsSelectColumns(hasType))
        .order('created_at', { ascending: false })
        .limit(200);
      if (sellerFilter) query = query.eq('seller_id', sellerFilter);
      if (hasType && mode === 'rent') query = query.eq('listing_type', 'rent');
      if (hasType && mode === 'sale') query = query.eq('listing_type', 'sale');

      const { data, error: err } = await query;
      if (err) throw err;

      setRows((data ?? []) as unknown as ListingRow[]);
    } catch (e) {
      const msg = e instanceof Error ? e.message : String(e);
      setError(msg);
      setRows([]);
    } finally {
      setLoading(false);
    }
  }, [sellerFilter, mode]);

  useEffect(() => {
    load();
  }, [load]);

  useEffect(() => {
    if (mode === 'rent') setTypeFilter('rent');
    else if (mode === 'sale') setTypeFilter('sale');
    else if (typeParam === 'rent' || typeParam === 'sale') setTypeFilter(typeParam);
  }, [typeParam, mode]);

  const pageTitle =
    mode === 'rent' ? 'Rentals' : mode === 'sale' ? 'For sale' : typeFilter === 'rent' ? 'Rentals' : typeFilter === 'sale' ? 'For sale' : 'All listings';
  const pageLead =
    mode === 'rent'
      ? 'Machinery listed for rent in the app — price is per day, week, or month.'
      : mode === 'sale'
        ? 'Machinery listed for sale (one-time purchase).'
        : 'All marketplace ads. Use tabs to separate sale vs rent.';

  const filtered = useMemo(() => {
    return rows.filter((r) => {
      if (statusFilter !== 'all' && r.status !== statusFilter) return false;
      if (featuredOnly && !r.is_featured) return false;
      if (typeFilter !== 'all') {
        if (listingTypeOf(r) !== typeFilter) return false;
      }
      if (categoryFilter !== ALL_CATEGORIES_FILTER) {
        if (normalizeMachineryCategory(r.category) !== categoryFilter) return false;
      }
      if (cityFilter.trim()) {
        const hay = (r.city ?? '').toLowerCase();
        if (!hay.includes(cityFilter.trim().toLowerCase())) return false;
      }
      return true;
    });
  }, [rows, statusFilter, featuredOnly, typeFilter, categoryFilter, cityFilter]);

  async function toggleFeatured(row: ListingRow) {
    setBusyId(row.id);
    const { error: err } = await supabase.from('listings').update({ is_featured: !row.is_featured }).eq('id', row.id);
    setBusyId(null);
    if (err) setError(err.message);
    else await load();
  }

  async function setStatus(row: ListingRow, status: 'active' | 'sold') {
    setBusyId(row.id);
    const { error: err } = await supabase.from('listings').update({ status }).eq('id', row.id);
    setBusyId(null);
    if (err) setError(err.message);
    else await load();
  }

  async function confirmDelete() {
    if (!deleteId) return;
    setBusyId(deleteId);
    const { error: err } = await supabase.from('listings').delete().eq('id', deleteId);
    setBusyId(null);
    setDeleteId(null);
    if (err) setError(err.message);
    else await load();
  }

  return (
    <div className="page">
      <header className="page-header">
        <div>
          <h2 className="page-title">{pageTitle}</h2>
          <p className="page-lead">{pageLead}</p>
        </div>
        <button type="button" className="btn btn-accent btn-sm" onClick={() => setEditRow('new')}>
          + New listing
        </button>
      </header>
      <ListingMarketNav />
      {!dbHasListingType && (
        <p className="schema-hint">
          Rent vs sale uses title prefix (<code>Rent:</code>) until you run{' '}
          <code>supabase/migrations/20261210_listing_type.sql</code> in Supabase SQL Editor. Listings still load
          normally.
        </p>
      )}
      {sellerFilter && <p className="muted">Filtered by seller {sellerFilter}</p>}
      <div className="filters">
        <select value={statusFilter} onChange={(e) => setStatusFilter(e.target.value as typeof statusFilter)}>
          <option value="all">All status</option>
          <option value="active">Active</option>
          <option value="sold">Sold / rented out</option>
        </select>
        {!lockType && (
          <select value={typeFilter} onChange={(e) => setTypeFilter(e.target.value as typeof typeFilter)}>
            <option value="all">All types</option>
            <option value="sale">For sale only</option>
            <option value="rent">Rentals only</option>
          </select>
        )}
        {lockType && (
          <span className={mode === 'rent' ? 'badge badge-rent' : 'badge badge-sale'}>
            {mode === 'rent' ? 'Rentals only' : 'For sale only'}
          </span>
        )}
        <label className="check-inline">
          <input type="checkbox" checked={featuredOnly} onChange={(e) => setFeaturedOnly(e.target.checked)} />
          Featured only
        </label>
        <select value={categoryFilter} onChange={(e) => setCategoryFilter(e.target.value)}>
          <option value={ALL_CATEGORIES_FILTER}>All categories</option>
          {MACHINERY_CATEGORIES.map((c) => (
            <option key={c} value={c}>
              {c}
            </option>
          ))}
        </select>
        <input
          type="search"
          placeholder="City filter…"
          value={cityFilter}
          onChange={(e) => setCityFilter(e.target.value)}
          aria-label="Filter by city"
        />
      </div>
      {error && <p className="error">{error}</p>}
      {loading ? (
        <Loading />
      ) : error ? null : filtered.length === 0 ? (
        <EmptyState
          message={
            typeFilter === 'rent'
              ? 'No rental listings yet.'
              : typeFilter === 'sale'
                ? 'No for-sale listings yet.'
                : 'No listings match filters.'
          }
          hint={
            typeFilter === 'rent'
              ? 'Rentals are posted from the app (+ → Rent). Sale ads are under For sale.'
              : undefined
          }
        />
      ) : (
        <div className="table-wrap">
          <table className="data-table">
            <thead>
              <tr>
                <th />
                <th>Title</th>
                <th>Category</th>
                <th>Type</th>
                <th>Price</th>
                <th>Status</th>
                <th>Actions</th>
              </tr>
            </thead>
            <tbody>
              {filtered.map((row) => (
                <tr key={row.id}>
                  <td>
                    <ImageThumb src={row.image_urls?.[0]} alt="" />
                  </td>
                  <td>
                    <strong>{row.title}</strong>
                    <br />
                    <span className="muted">{row.city ?? '—'}</span>
                    {row.is_featured && (
                      <>
                        <br />
                        <span className="badge badge-accent">Featured</span>
                      </>
                    )}
                  </td>
                  <td>{row.category}</td>
                  <td>
                    {listingTypeOf(row) === 'rent' ? (
                      <span className="badge badge-rent">Rent{row.rent_period ? ` / ${row.rent_period}` : ''}</span>
                    ) : (
                      <span className="badge badge-sale">Sale</span>
                    )}
                  </td>
                  <td className="price">{formatListingPrice(row)}</td>
                  <td>{row.status}</td>
                  <td className="actions">
                    <Link className="btn btn-sm btn-secondary" to={`/listings/${row.id}`}>
                      View
                    </Link>
                    <button type="button" className="btn btn-sm btn-accent" onClick={() => setEditRow(row)}>
                      Edit
                    </button>
                    <button type="button" className="btn btn-sm btn-secondary" disabled={busyId === row.id} onClick={() => toggleFeatured(row)}>
                      {row.is_featured ? 'Unfeature' : 'Feature'}
                    </button>
                    {row.status === 'active' ? (
                      <button type="button" className="btn btn-sm btn-secondary" disabled={busyId === row.id} onClick={() => setStatus(row, 'sold')}>
                        {listingTypeOf(row) === 'rent' ? 'Rented out' : 'Sold'}
                      </button>
                    ) : (
                      <button type="button" className="btn btn-sm btn-secondary" disabled={busyId === row.id} onClick={() => setStatus(row, 'active')}>
                        Active
                      </button>
                    )}
                    <button type="button" className="btn btn-sm btn-secondary" disabled={busyId === row.id} onClick={() => setDeleteId(row.id)}>
                      Delete
                    </button>
                  </td>
                </tr>
              ))}
            </tbody>
          </table>
        </div>
      )}
      <ConfirmDialog
        open={deleteId !== null}
        title="Delete listing?"
        body="This permanently removes the ad. Sellers cannot undo from the app."
        confirmLabel="Delete"
        onConfirm={confirmDelete}
        onCancel={() => setDeleteId(null)}
      />
      {editRow !== null && (
        <ListingEditorModal
          listing={editRow === 'new' ? null : editRow}
          sellerId={sellerFilter || undefined}
          onClose={() => setEditRow(null)}
          onSaved={load}
        />
      )}
    </div>
  );
}
