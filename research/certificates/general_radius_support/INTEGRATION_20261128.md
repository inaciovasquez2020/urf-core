# Selective integration of PR #597

Source: 8e3857350353e43f3e1f93122e5269148c9f1d05. Integration base: 13f60da5682bcbc7ea6f12aa881fb8a98c68ed18.

The eight Lean modules, six historical certificate files, and two multiscale research files are preserved as identical Git blobs. The original manuscript's "no new Lean build" and "no production library edits" statements describe its paper-proof checkpoint, not the later Lean radius-support development or this integration. The historical certificate describes an isolated Mac candidate; it is not fresh verification of this branch. The dedicated CI workflow is intended to build the URF umbrella, audit all 54 declarations from that import, run the current full regression suite, and replay the bounded Set Cover audit. Fresh results are pending until that workflow completes.

The formal target is `URF.EntropyBridge.Multiscale.radiusCycles_eq_boundedSupportCycleSpace` for finite simple graphs over a field, plus its supporting circulation and basis results. Other manuscript results, including NP-completeness and W[2]-hardness, remain paper-level arguments; bounded F2 computation is not a proof. Independent scholarly review and novelty assessment remain open. No P vs NP resolution or universal URF closure is asserted.

The older maintenance changes and partial staged CI from #597 are intentionally excluded. No changes to dependency pins or existing test assertions are proposed. PR #597 remains preserved.
