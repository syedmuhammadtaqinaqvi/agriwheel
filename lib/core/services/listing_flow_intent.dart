/// Remembers Home Buy / Rent / Sell pill so FAB opens the matching list flow.
class ListingFlowIntent {
  ListingFlowIntent._();

  static final ListingFlowIntent instance = ListingFlowIntent._();

  /// 0 = Buy browse, 1 = Rent browse, 2 = Sell (sheet).
  int homePillIndex = 0;
}