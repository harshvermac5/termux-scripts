# file-maintenance.sh

* Tired of clutter in your Downloads folder? Moving files from the Downloads folder to their respective folders can be tedious.

* Try this file maintenance script. It automatically moves downloaded files from the Downloads folder to the Documents, Music, and Pictures folders.

* Highly customizable and easily expandable to suit different use cases.

# rsync-backup-termux.sh

* Photos scattered all over the place? Got music you can't afford to lose? Documents that took years to create, or homework you'd rather keep private?

* This backup script uses `rsync`, `ssh`, and `termux-setup-storage` to back up your files to a defined remote location.

* Only requires `rsync` and `ssh` to be installed in the Termux environment (assuming the receiving device already has an SSH server installed).

* Enter the remote device's IP address using `--ip xx.xx.xx.xx` as a parameter while running the script. You can also hardcode a static IP address directly in the script.

* Running the script presents a list of backup options, which can be selected using their respective numbers.

```sh
Backup Options:
  0) Quit
  1) Backup Pictures
  2) Backup Documents
  3) Backup Music
  4) Backup Videos
  5) Backup Extra Files
  6) Backup All

Enter your choice:
```

* **Note:** It is recommended to connect to the remote device using `ssh-copy-id username@xx.xx.xx.xx` the first time. This stores your public SSH key on the remote device and reduces the need to enter passwords manually.

* If you encounter a "no public key" error, running `ssh-keygen` will generate one instantly.

# sort-by-orientation.sh

* Homework folders getting too large to manage? Or perhaps you're a fan of downloading meme videos but find them difficult to organize?

* This script uses `ffmpeg` to analyze video files in the folder defined by the `TARGET_DIR` variable and creates Horizontal, Vertical, and Square subfolders.

* It then moves the files into their respective folders based on orientation, making them easier to manage.

# start-vnc-server.sh && stop-vnc-server.sh

* Helper scripts for starting and stopping a VNC server with minimal effort.

* The start script contains settings such as the `-listen` value, which determines the VNC port (`5900 + listen value`), along with the display resolution.

* The stop script automatically lists all active VNC sessions and terminates them one by one. It also removes leftover lock files to ensure a clean start next time.

# start-ssh-server.sh && stop-ssh-server.sh

* Helper scripts for starting and stopping the SSH server with a single command.

# xstartup

* Place this file in `~/.vnc/`.

* Starts a VNC session with XFCE and launches a full Chromium browser after a 2-second delay.

* Requires `x11-repo`, `tigervnc`, `xfce4`, and `chromium` to be installed.

* Install everything at once with:

```sh
pkg install x11-repo tigervnc xfce4 chromium
```

* Configure a VNC password using `vncserver -localhost`. If you want to change it later, use `vncpasswd`.

* Finally, set your display variable:

```sh
export DISPLAY=":1"
```

* For more details, visit the Termux graphical environment wiki.

* I recommend using AVNC Viewer to connect to the VNC server and view the desktop.

```txt
Address: 127.0.0.1:5901
Name: Termux
```

* Enjoy!

# termux-widget

* Helper scripts that allow you to run primary scripts with a single tap from the Android home screen.

* These scripts should be placed inside `~/.shortcuts/`.

* **Informational:** `#!/usr/bin/env bash` is generally recommended for portability across environments. However, this lookup is not available through Termux Widget, so the primary scripts use the following shebang instead:

```sh
#!/data/data/com.termux/files/usr/bin/bash
```

* Currently includes:

1. **arrange-downloads** – Runs `file-maintenance.sh` to organize downloaded files with a single tap.
2. **backup-all** – Runs `rsync-backup-termux.sh` with option `6` to back up all files in one go. Falls back to the default static IP configured in the script. Non-destructive by default.
3. **sort-ext** – Runs `sort-by-orientation.sh` to sort video files based on orientation.
4. **start-ssh-server** – Starts the SSH server with a single tap. Preferred over starting it automatically at boot for security and battery considerations.
5. **stop-ssh-server** – Stops the SSH server with a single tap, saving a bit of battery life.
6. **start-vnc-server** – Instantly starts the VNC server using the settings defined in `start-vnc-server.sh`. Combined with AVNC's "connect on startup" feature, it provides a desktop-like experience on a smartphone.
7. **stop-vnc-server** – Instantly terminates the VNC server by running `stop-vnc-server.sh`.



- NOTE: All of these scripts were created with the help of AI. I use it as a learning tool, not as a replacement for understanding. Rather than blindly accepting the generated code, I review every function, ask for explanations, and look for alternative approaches to better understand how and why it works.

- These projects are small attempts to solve real-world problems while helping me learn more about computers, scripting, and system administration along the way.

**Thanks and Regards**
_Harsh Verma_
