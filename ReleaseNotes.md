New in 2.4
- 2.4.1: the list of applications no longer fails to load when the location of your address is unknown.
- 2.4.1: Technical: replaced obsolete calls in the location and login code.
- No changes in features or behavior.
- Security: the cloud application now runs on Java 25.0.5.1, which has the fix for Java4Shell.
- Technical: updated to Vaadin 25.4.1, and updated the library that finds the location of the user.

New in 2.3
- OWLCMS 69 and later: the control panel version comes from the OWLCMS image; the cloud no longer overrides it.
- OWLCMS 69 and later: each OWLCMS app gets a control panel token, needed for privileged actions that expect the operator to have access to the cloud console. Copy it with the copy icon; Generate/Regenerate replaces it.

New in 2.2
- Home page links updated to the reorganized documentation, including the new Tracker cloud scoreboards instructions.
- Show prereleases

New in 2.1
- Postgres database will now be turned off when turning OWLCMS off so no charges are incurred except inexpensive disk space
- Better user interface highlights for running/stopped status
- Better default selection if running a prerelease version of the apps.

New in 2.0
- 2.0.8: initial view was not showing the capture templates
- 2.0.8: restrict visibility to applications created by specific account used for login
- 2.0.4: Version fetches in background.
- 2.0.3: Fetch prerelease versions, fallback if Github rate-limiting has triggeed.
- 2.0.0: Lauch multiple OWLCMS and multiple trackers, connect them pairwise to each other


Built as fly.io Docker container and released at
https://owlcms-cloud.fly.dev