# Vorta schedules backups to a remote repository only while NetworkManager
# reports a default route. A host whose uplink NetworkManager does not manage
# never gets there, so nothing is scheduled although it is online. The patch
# adds a per-profile setting for the required network (Schedule > Networks);
# the default keeps the stock behaviour. Drop it once a Vorta release has the
# setting.
_final: prev: {
  vorta = prev.vorta.overridePythonAttrs (old: {
    patches = (old.patches or []) ++ [./vorta-network-level.patch];
    # nixpkgs skips the unit tests; run the ones that cover the patch. They
    # hang on a dialog when borg is missing.
    nativeCheckInputs = old.nativeCheckInputs ++ [prev.borgbackup];
    disabledTestPaths = prev.lib.remove "tests/unit" old.disabledTestPaths;
    enabledTestPaths = [
      "tests/network_manager"
      "tests/unit/test_import_export.py"
      "tests/unit/test_migrations.py"
      "tests/unit/test_networks_page.py"
      "tests/unit/test_scheduler.py"
    ];
  });
}
# vim: set ts=2 sw=2 et ai list nu

