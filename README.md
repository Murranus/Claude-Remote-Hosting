# Claude Remote Hosting

Keep Claude and your other projects running on a MacBook with the lid closed, then put normal sleep back. It is one short Bash script with nothing to install.

macOS sleeps when you shut the lid, which stops builds, downloads and coding agents. `closed-lid.sh` turns on the `pmset disablesleep` setting for a set time and turns it off again when the time is up, the battery runs low, or you quit.

## Use

```bash
git clone https://github.com/Murranus/Claude-Remote-Hosting.git
cd Claude-Remote-Hosting
sudo bash closed-lid.sh          # 4 hours, stops at 25% battery
sudo bash closed-lid.sh 8 40     # 8 hours, stops at 40% battery
```

Press Ctrl-C to stop early. Keep the terminal window open, because closing it also ends the session. The battery limit applies only when the Mac is unplugged.

It needs `sudo` because macOS only lets an administrator change this setting. The script is short, so read it before you run it.

## Before you rely on it

- **Heat:** a closed MacBook cools less well. Don't run this in a bag or other tight space.
- **Force-quit or crash:** the script can't clean up if it is killed with `kill -9` or the Mac loses power. Restore normal sleep with `sudo pmset -a disablesleep 0`.
- **Undocumented setting:** `disablesleep` isn't in the `pmset` manual, so behavior may vary by Mac and macOS version. Try a short run first.
- **Other keep-awake apps:** on exit the script always turns normal sleep back on, even if another app had turned it off.

It keeps the Mac awake, but does not set up remote access or a network connection, and it doesn't host anything in the cloud. If the Mac shuts down or goes offline, your projects stop being reachable.

This is an independent project, not made or endorsed by Anthropic.

## Test

```bash
sudo bash test/run.sh
```

The tests use a fake `pmset`, so they never change your sleep settings. They check the script's logic, not whether a particular Mac stays awake.

## License

[MIT](LICENSE)
