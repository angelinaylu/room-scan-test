# RoomScan

A small iPhone app that scans a room with Apple RoomPlan and exports:

- `room.json`: walls, doors, windows, openings and furniture with sizes and positions in meters. Use this one in three.js.
- `room.usdz`: the same scan as a 3D model.

GitHub's cloud Mac compiles it. Sideloadly signs and installs it from Windows.

## 1. Build it

1. Create a **public** GitHub repo. Public repos get free Mac build time; private ones have a small monthly allowance.
2. In this folder, run:

   ```
   git init -b main
   git add .
   git commit -m "Add RoomScan"
   git remote add origin https://github.com/YOUR_NAME/YOUR_REPO.git
   git push -u origin main
   ```

3. On GitHub, open **Actions** and wait for "Build iPhone app" to finish.
4. Open that run, download **RoomScan-ipa** under Artifacts, and unzip it to get `RoomScan.ipa`.

If the build fails, open the red step and copy the lines containing `error:`.

## 2. Install it

1. On Windows, install iTunes and iCloud from Apple's website, not the Microsoft Store versions.
2. Install Sideloadly from https://sideloadly.io.
3. Plug in the iPhone and tap **Trust**.
4. In Sideloadly, choose `RoomScan.ipa`, enter an Apple ID and click **Start**. A second, free Apple ID keeps your main one out of it.
5. On the iPhone, open Settings > General > VPN & Device Management and trust your Apple ID.
6. Turn on Settings > Privacy & Security > Developer Mode, then restart. The switch may only appear after step 4.

With a free Apple ID the app stops opening after 7 days. Run step 4 again with the same Apple ID to renew it.

## 3. Scan

1. Open RoomScan, tap **Start scan** and allow the camera.
2. Turn the lights on, open the curtains, and move slowly around the room, covering each wall from floor to ceiling.
3. Tap **Finish scan**, wait for the model, then tap **Export**.
4. Send the files to your PC through iCloud Drive, Google Drive or email. Copies also stay on the phone in Files > On My iPhone > RoomScan.

## 4. View it on Windows

Open `viewer/index.html` in a browser and choose `room.json`. `viewer/sample-room.json` is a made-up room for trying it before you have a scan.

`buildRoom()` in the viewer is the part to reuse in the main app.
