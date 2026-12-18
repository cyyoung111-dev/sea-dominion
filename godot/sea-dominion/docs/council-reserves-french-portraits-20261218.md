# Council reserve and French portraits follow-up
Base release: df1f3ae7 (monthly naval command budget).
- The financial follow-up now distinguishes the ordinary cash forecast from the reserve shortfall after a proposed order. It does not place orders or block an otherwise authorized order.
- Commerce gains shown in council use the same +6 million as settlement. Starting small-country victory cash thresholds use that same naval command budget rather than the older national tax estimate. Already saved campaign targets remain unchanged.
- Three original portraits at 500 x 625, no archive photographs embedded:
  - René Godfroy — https://museedesetoiles.fr/piece/vice-amiral-godfroy/
  - Georges Robert — https://museedesetoiles.fr/piece/amiral-robert/
  - Pierre Barjot — https://museedesetoiles.fr/piece/amiral-barjot-3/ (later photo for likeness; wartime clothing is an illustration, not documentation).

Test entrypoints: `functional_suite.gd`, `council_expert_ui_suite.gd`, `council_reserve_portrait_suite.gd`. Existing functional test verifies the exact institutional source and that each new bundled portrait has distinct bytes.
