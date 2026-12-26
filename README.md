# Claude Remote Hosting

**Close your MacBook, leave it running, and keep working with Claude Code from your phone.**

Claude Code's [Remote Control](https://code.claude.com/docs/en/remote-control) lets you steer a session on your own computer from the Claude app or a browser. But the session runs on your Mac, so when you shut the lid, the Mac sleeps and the work stops until it wakes.

This project fixes that with one short script. It keeps the Mac awake with the lid closed for a set time, then puts normal sleep back. It works just as well for builds, downloads, bots and local servers.

[Quick start](#quick-start) · [Use cases](#use-cases) · [How it works](#how-it-works) · [Comparison](#how-it-compares) · [Safety](#safety-and-limits) · [Troubleshooting](#troubleshooting)

## Quick start

You need a MacBook, an administrator password and an internet connection. For remote access, you also need Claude Code on a plan that includes [Remote Control](https://code.claude.com/docs/en/remote-control#requirements).

**1. Download the project**

```bash
git clone https://github.com/Murranus/Claude-Remote-Hosting.git
cd Claude-Remote-Hosting
```

**2. Keep the Mac awake.** Leave this terminal window open.

```bash
sudo bash closed-lid.sh          # 4 hours, stops at 25% battery
sudo bash closed-lid.sh 8 40     # 8 hours, stops at 40% battery
```

**3. Start Claude Code in a second terminal window**

```bash
cd path/to/your/project
claude remote-control
```

**4. Connect your phone.** Press the spacebar to show a QR code, then scan it to open the session in the Claude app.

**5. Close the lid.** Send a message from your phone to check that it still answers.

When you're done, press Ctrl-C in the first window. Normal sleep comes back right away.

## Use cases

| You want to | What to do |
|---|---|
| Leave your desk while Claude Code finishes a task | Follow the quick start and approve steps from your phone |
| Run a long build, test suite, download or data job | Start the job, run the script, close the lid |
| Test a bot or script for a few hours | Same, with the Mac plugged in |
| Reach a local web app or terminal from elsewhere | Run the script and add a private network such as Tailscale |

**Use a cloud server instead** for anything that must run all day, every day. A laptop can lose power, Wi-Fi or battery.

## How it works

macOS sleeps when the lid closes, and its built-in `caffeinate` command doesn't prevent that. A system setting, `pmset disablesleep`, does. The script manages that setting for you:

1. It checks your input before changing anything.
2. It turns the setting on and confirms that macOS accepted it.
3. It checks the time and battery every 30 seconds.
4. It restores normal sleep when time runs out, the battery reaches your limit, you press Ctrl-C, or the terminal closes.

## How it compares

Several good apps use the same macOS setting. This project's advantage is that it leaves less behind on your Mac:

- **No standing admin access.** The four apps below add a rule that lets the sleep setting be changed without a password, and it stays until removed. This script asks for your password when you run it and adds no rule.
- **Nothing to install.** There is no app, background helper or login item.
- **Easy to check.** It is one commented Bash file that you can read in a few minutes.
- **Always has an end time.** There is no "on until I remember" mode.

| | Type | Standing password-free rule | Low-battery stop |
|---|---|---|---|
| **This project** | One Bash script | **No** | Yes |
| [Sleepless](https://github.com/Aboudjem/Sleepless) | Menu bar app | Yes | Yes |
| [LidAwake](https://github.com/TurboKach/LidAwake) | Menu bar app | Yes | Separate on/off setting for battery |
| [Insomnia](https://github.com/krishhgg/Insomnia) | Menu bar app | Yes | Yes |
| [Double Shot](https://github.com/noahelhadedy/double-shot) | Menu bar app | Yes, for lid-closed mode | Yes |

**Choose one of the apps instead** if you want a menu bar switch or extra protection. Double Shot, for example, detects when coding agents are working and stops if the Mac gets warm. This script does neither.

*Based on each project's public documentation in December 2026. Spotted a mistake? Please open an issue.*

## Safety and limits

- **Heat:** a closed MacBook cools less well, and this script does not monitor temperature. Keep the Mac on a hard, open surface, never in a bag.
- **Force-quit or power loss:** the script can't clean up after `kill -9` or a crash. Run `sudo pmset -a disablesleep 0` to restore normal sleep.
- **Undocumented setting:** `disablesleep` isn't in the `pmset` manual, so results may vary by Mac and macOS version. Try a short run first.
- **Other keep-awake apps:** this script always turns normal sleep back on when it ends, even if another app had turned it off.
- **Not cloud hosting:** if the Mac shuts down or goes offline, you can't reach it.

## Troubleshooting

| Problem | Fix |
|---|---|
| `Run with sudo` | Put `sudo` in front of the command |
| `macOS did not accept the setting` | Your Mac or macOS version may not support it, or your workplace may manage sleep settings |
| The Mac still sleeps | Check that the first window is still running, then run `pmset -g \| grep SleepDisabled`. It should show `1` |
| The Mac won't sleep afterwards | Run `sudo pmset -a disablesleep 0` |
| The phone can't connect | Check the Mac's internet, then see the [Remote Control docs](https://code.claude.com/docs/en/remote-control#troubleshooting) |

## Project files

```text
closed-lid.sh                 the script
test/run.sh                   tests
test/mock/                    fake macOS commands used by the tests
.github/workflows/test.yml    runs the tests on every push
```

Run the tests with `sudo bash test/run.sh`. They use a fake `pmset`, so they never change your sleep settings. They check the script's logic, not whether a particular Mac stays awake.

## License

[MIT](LICENSE). This is an independent project, not made or endorsed by Anthropic.
