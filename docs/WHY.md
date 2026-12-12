# Why this project, and why Linux and not Windows

**In Romanian, in one line:** oamenii cu Linux au alternative, dar cei cu ani de proiecte în aplicații Mac nu au o punte; iar de ce Linux
și nu Windows: hardware bun declarat „învechit", reclame și telemetrie, actualizări pe care nu le poți opri; iar open source înseamnă că
tehnologia rămâne a utilizatorului. Mai jos: cifrele, sursele și ce NU spun datele.

## Question 1: "Linux users have open source alternatives or the terminal, and everybody else just buys a Mac"
- We do not replace Ardour, Blender or Krita. Whoever starts from zero can pick open source and should.
- The people this is for: artists, studios and labels with years of projects, plugins and collaborators in Mac formats (GarageBand,
  Hype, Keynote ...) who want to leave one vendor's hardware without losing that work. A compatibility layer is the bridge.
- Hardware lock-in: Apple's macOS license grants a limited licence to run on Apple-branded computers (older versions of the Software
  License Agreement; check the current text): <https://www.apple.com/legal/sla/>, e.g. <https://apple.com/legal/sla/docs/AppleConfigurator.pdf>.

## Question 2: "Why Linux and not Windows?"
What the sources support:
- **Hardware declared obsolete.** Windows 10 support ended on 14 October 2025
  (<https://support.microsoft.com/en-us/windows/windows-10-support-ends-on-october-14-2025-2ca8b313-1946-43d3-b55c-2b95b107f281>).
  Windows 11 requires UEFI with Secure Boot and TPM 2.0 (<https://learn.microsoft.com/windows/whats-new/windows-11-requirements>).
  An estimate by Canalys, cited by TechSpot, counts about 240 million PCs without an upgrade path
  (<https://www.techspot.com/news/107214-microsoft-emails-windows-10-users-recommending-recycling-or.html>); other estimates differ.
- **Telemetry.** On Windows 11 Home the required diagnostic data cannot be turned off completely; "Diagnostic data off" is only
  supported on Enterprise, Education and Server (<https://www.majorgeeks.com/content/page/3_ways_to_stop_sending_diagnostic_data.html>,
  <https://www.techrepublic.com/article/turn-off-telemetry-system-usage-data-collection/>; the TechRepublic guide is from 2022).
- **Ads and Copilot promotion.** Start menu recommendations/ads since 2024
  (<https://www.windowscentral.com/software-apps/windows-11/windows-11-start-menu-is-testing-out-controversial-ads>,
  <https://www.techradar.com/computing/windows/im-fed-up-with-ads-in-windows-11-but-microsoft-may-introduce-yet-another-one-to-the-start-menu>);
  Copilot prompts in the Start menu were in testing in 2025
  (<https://www.windowslatest.com/2025/08/18/microsoft-is-testing-copilot-ads-in-windows-11-start-menu-to-push-microsoft-365-copilot>).
- **Recall.** Snapshots of the screen every few seconds, **opt-in, stored locally, not sent to Microsoft**, per Microsoft's own documentation
  (<https://support.microsoft.com/windows/privacy-and-control-over-your-recall-experience-d404f672-7647-41e5-886c-a3c59680af15>,
  <https://learn.microsoft.com/windows/client-management/manage-recall>). We do not claim it is forced.
- **Updates.** Pause for at most 35 days at a time, which can be extended again and again
  (<https://support.microsoft.com/windows/manage-updates-in-windows-643e9ea7-3cf6-7da6-a25c-95d4f7f099fe>,
  <https://www.engadget.com/computing/forced-windows-updates-can-now-be-paused-forever-200338487.html>); Home has no Group Policy editor.
  So: they cannot be switched off for good on Home, only postponed.
- **Memory.** Idle RAM in a Linus Tech Tips test: Windows 11 about 9.3 GB, Linux Mint about 4.7 GB (reported by Notebookcheck, "Windows 11
  vs Linux RAM usage in web browsing and gaming reveals big difference"); Fedora about 33% of 8 GB vs Windows about 85% on a Dell XPS 13
  (PhoneBuff, reported by <https://itsfoss.com/news/fedora-beats-windows-11/>). Results depend on the system and the installed memory.

## The trend, honestly
- Steam Hardware Survey: Linux crossed 5% for the first time in March 2026 (5.33%,
  <https://www.techpowerup.com/347961/steam-on-linux-surpasses-5-market-share-in-the-latest-survey-update>), up from about 2.3% a year
  before (<https://www.pcworld.com/article/2960810/the-steam-deck-pushes-linux-past-a-new-milestone-3-percent-of-steam-gamers.html> and
  GamingOnLinux). It then fell back: about 4.0% in July 2026
  (<https://gamingonlinux.com/2026/08/linux-back-over-4-percent-in-the-july-2026-steam-survey>) and about 3% later. Steam is a sample of
  gamers and the Steam Deck skews it.
- StatCounter desktop share, August 2026: Windows about 63%, Linux about 8.8% (<https://gs.statcounter.com/os-market-share/desktop/worldwide>);
  its "Unknown" category and month-to-month jumps make this unreliable.
- **What the data does not say:** that Windows is declining. On Steam, Windows 11 passed 70% of users
  (<https://www.windowscentral.com/gaming/pc-gaming/windows-11-new-milestone-steam-over-70-percent-share>) and Windows stays dominant.
  The honest claim is that Linux left the niche and that Microsoft's own decisions (end of Windows 10, TPM 2.0) are pushing hardware out.
- Governments: Schleswig-Holstein moved about 30,000 public employees off Microsoft 365 to LibreOffice, Nextcloud and Linux workstations,
  first for cost, then for security and sovereignty (<https://nextcloud.com/c/uploads/2026/10/schleswig-holstein-success-story.pdf>,
  <https://www.capgemini.com/insights/research-library/a-conversation-with-dirk-schrodter/>); sources with an interest in open source.

## The philosophy
You paid for the hardware; you should be able to run on it what you want. Open source keeps the technology in the user's hands; an open
compatibility layer (like Proton did for games on the Steam Deck) removes the lock-in without asking anybody's permission. Our code is
open (BSD) and the declaration of what existed before and what was built at the event is in [DECLARATION.md](../DECLARATION.md).
