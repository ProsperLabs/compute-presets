# Reader study

The server of one study by invitation, on a droplet of its own. It runs the reviewed image of the reader-study tool by its digest.

- **One recipe for every study.** The console starts it from the page Studies, under the study's own short name. `{address}` in
  `settings.env` becomes the tool's own address.
- **It opens with an invitation link only.** Without one, its page says that the study is by invitation.
- **Neither of its two values is a password.** The console fills in both when a study is started: `STUDY_TEAM_KEYS` is the public
  half of the console's own key for this one study, and `STUDY_COPY_FOR` says for whom the server seals its copies. The other
  halves are never here.
- **The scans** lie in `stay/` on the tool's volume, and leave it within an hour after the closing day. No copy holds them.
- **A change waits.** A study's server keeps the version it was started with. A merged change here reaches the next study by
  itself, and one that is there already only when an administrator lets it in on that study's page.
- **P4 for now**: stand-ins for the scans, and the study team's own answers. Before readers are invited it becomes P3 here, and
  needs the privacy officer's yes, recorded in the console.
