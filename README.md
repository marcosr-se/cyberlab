# Cyberlab

A cybersecurity lab that runs on your own computer: lessons, isolated machines to break and repair, and a terminal in the browser.

- **Open it:** double click `Open Cyberlab.command`, or run `npm start` and go to http://localhost:5180.
- **Needs:** Node 22 or later and Docker Desktop. The first machine takes several minutes to build.
- **Your progress and notes:** `progress.json`. Copy that file to keep a backup.
- **Test without Docker:** `npm test`. **Solve and check the rooms that have changed:** `npm run verify`, or `npm run verify -- all` (it stops the running room).
- **Add a room:** a row in `tools/catalog.txt`, a folder in `rooms/` and an image in `images/`. The plan, in Spanish, is in `PLAN.md`.
- **Rebuild the map after changing the catalog:** `python3 tools/catalog.py tools/catalog.txt PLAN.md`

The machines are vulnerable on purpose. They have no internet access and only this computer can see them. Do not publish their ports.
