# Momentum guide

Enter `/momentum` to open or close settings. Press Escape to close the menu, including during combat, while editing a setting, or with a dropdown open. Your edits are kept, and pending reset or delete confirmations are canceled. The compact, rounded bar attaches to the chat window automatically.

**Bar mode**, **Pause session**, and **Reset session** stay at the top of settings on every page. Reset saves the current session and starts a fresh one with one click. **Reset...** contains separate actions for settings, so resetting a session does not change your layout.

Open or close settings sections by their headings. Their open state stays with your character. Searching can open sections temporarily without replacing your saved choices. Hover a **(?)** for an explanation. **Use a tab dropdown** under Appearance replaces the page buttons with a dropdown when you prefer a smaller header.

## Install and update

If updating a running copy, enter `/addon unload momentum` first. Extract the `momentum` folder from the release ZIP into your Phoenix client's `addons` folder. Check that the result is `addons/momentum/momentum.lua`, then enter `/addon load momentum`.

Momentum waits until your character has been ready in-game for three seconds before it starts. This applies to launcher startup, manual loads and reloads. Zoning during the wait starts the three seconds over. Momentum commands entered while it is waiting run once it is ready.

Tracking starts before the remaining client searches finish across frames. The bar appears when those checks are done. Saved timers use the game clock, and sound folders are read only when you open a sound list.

Settings, profiles, shared layouts, session and event history, recorded cooldowns, and custom sounds live in `config/addons/momentum/`, separate from the addon files. Addon updates must leave that folder untouched. You can copy it elsewhere to back up your setup. Updating the addon does not require resetting settings or deleting old sessions.

## Choose a bar mode

Use **Bar mode** at the top of settings to choose **EXP**, **Merits**, **Farming**, **Dynamis**, **Assault**, **Limbus**, **BCNM**, **KSNM**, or **ENM** whenever you want. Each keeps its own readouts, order, labels, and dividers. Use Display to arrange the selected mode. Your choice stays selected when you close settings, reload Momentum, or change zones, even when automatic layout switching is on.

**EXP** shows EXP progress. **Merits** shows LP/HR, stored merit points, LP to the next merit, and the next-merit timer by default. **Farming** starts with personal item totals, Items/HR, net gil, Gil/HR, and Inventory free slots. **Dynamis** uses your Dynamis readouts. The other five modes use their saved event readouts. All can be selected outside their event; readings without a current run stay unknown. Choosing a mode does not start a run or reset collection.

Choose **Automatic** to resume **Switch saved EXP / Merits layouts**, **Switch layouts in Dynamis**, and **Switch event layouts in Automatic** according to your saved choices. Automatic uses the same layouts you arrange manually, including added readouts. It does not change those switching options. Event switching restores the previous layout when you leave.

**Farming > Use Farming outside events** lets Automatic use your Farming layout between detected events. It starts off. Detected event layouts retain priority when their switching options are on, and Farming returns afterward. Turning the Farming fallback off restores your normal saved layout. Choosing Farming manually keeps that choice until you change Bar mode.

While using Automatic, **Readouts and order** names the saved layout you are editing, such as **Editing EXP layout** or **Editing Limbus layout**. This follows the layout being edited, including when automatic switching is off.

Bar mode only changes the display. It never changes your EXP/merit mode in the game or resets your session, event run, or timers. Event tracking continues when you select EXP or Merits.

You can also use `/momentum mode exp`, `/momentum mode merits`, `/momentum mode farming`, `/momentum mode dynamis`, `/momentum mode assault`, `/momentum mode limbus`, `/momentum mode bcnm`, `/momentum mode ksnm`, `/momentum mode enm`, or `/momentum mode auto`. The older `lp` command still selects Merits.

## Arrange the readouts

Open **Display** and drag a readout's handle to another position, or select it and use **Up**, **Down**, **First**, or **Last**. The checkboxes control visibility. Hidden readouts keep their place in the order.

To add your subjob, select **Job and level** in **Readouts and order**, then open **Selected readout** and turn on **Show subjob and level**. You can also search for **subjob** and choose **Job and level** to open that toggle. If the job readout is missing, add it under **Add readout > Progress > Job and level**. The toggle starts off. The bar keeps the main job icon and adds text such as `(WAR) 75 / NIN 37`.

The subjob level follows the game, including Level Sync. For example, WAR 75/NIN 37 synced to level 30 shows `(WAR) 75 (sync 30) / NIN 15`. If your subjob is unavailable or restricted, only your main job is shown. A known subjob with an unavailable level shows `--`. Pause and Reset session leave this live job information updating.

Set this choice in each layout where you want it. The Merits starter does not include **Job and level**, so add the readout there before enabling its subjob toggle. Automatic uses the saved choice for the layout it is showing. Profiles keep these choices too. Characters have their own settings unless **Use one layout for all characters** is on; shared layouts still show the current character's jobs and levels.

**Readout alignment** chooses Left, Center, or Right inside the bar. The whole row, including icons and dividers, moves together. Center keeps the row in the middle as the bar width changes. Readouts keep their selected order from left to right. This also applies to the inline preview and saved profiles. If separate alignment groups are enabled, each readout's group takes precedence; turn groups off to align the whole row together.

**Label position** chooses Before value or After value. Before value is the default: `EXP/HR 8,500` and `TNL 7,550`. After value shows `8,500 EXP/HR` and `7,550 TNL`. This changes the text within each readout; Readout alignment still chooses where the row sits in the bar.

Independent alignment groups can place selected readouts on the left, center, or right of the same bar. **Keep visible first** and **Display priority** choose which fields stay visible when space is short, without rearranging the remaining fields. A very narrow bar can still run out of space. **Show when** can limit a readout to EXP, LP, a running EXP chain timer, a food effect, Dedication, Level Sync, or a known value. Hidden fields do not leave stray dividers.

Each row in **Readouts and order** has Show and Divider checkboxes. The list starts with your chosen readouts. Use **Add readout** to browse Progress, Merit points and LP, Session, Gil, Storage, Farming, Buffs, Dynamis, Assault and battlefields, or Detailed statistics, or switch to **All readouts**. Filtering does not change the bar's order or visibility. The divider follows its readout when you change the order. The first visible readout in each alignment group never starts with a divider. The selected readout puts its label, divider, and colors first, with conditions and overflow controls under **More options**. Clear a label to show only its value and any built-in EXP or LP unit. Selecting **EXP chain timer** also gives you the **Below 10 seconds** text color, which defaults to red.

The **Divider style** choice sits beside the readout list. Choose a line, slash, dash, dot, asterisk, spaces, or no divider. **Add dividers to all** enables a divider between every visible readout; **Remove all dividers** turns them off. Adding a divider when the style is blank chooses a visible line. Hidden readouts never leave stray dividers. Under **Dividers and formatting**, enter custom text or change the gap and divider color; **Label separator** controls the separator inside a readout.

Starter layouts provide Minimal, Leveling, Merits, Farming, Dynamis, Assault, Limbus, BCNM, KSNM, and ENM arrangements. Merits shows LP/HR, stored merit points, LP to the next merit, and the next-merit timer, in that order. These four readings follow LP regardless of the main display mode. Farming shows Items received, Items/HR, net gil, Gil/HR, and Inventory free slots. Dynamis shows the zone, time left, time extensions, currency found, and relic armor found. Assault, BCNM, KSNM, and ENM start with the fight name, time left, objective, and status. Limbus starts with the route, time left, last identified floor, and coins found. Applying a starter changes the enabled readouts and order. The selector shows **Custom** when your chosen readouts or order differ from a starter layout. Save your preferred arrangement as a profile if you want to return to it later.

**Switch saved EXP / Merits layouts** is an optional checkbox beside Starter layout. It starts off and applies when **Bar mode** is **Automatic**. Turn it on to use your saved EXP layout while earning EXP and your saved Merits layout while earning LP. It follows actual job level and the client's earning mode, including LP overflow at a full level-75 EXP buffer. A level-75 job still follows merit mode while level synced below 75. It waits for usable character data during loading and zoning.

Automatic and manual selection share each mode's readouts, order, labels, dividers, and other display choices. Switching back restores your edits. Reloads and job changes do not reapply a starter layout; a mode with no saved setup starts with its compact starter once. Disabling automatic switching keeps the current arrangement. Changing the sample preview or **Show EXP or LP** does not trigger a layout switch. The option never changes the character's earning mode or session totals. Each client switches locally, even when characters share an appearance.

| Readout | What it shows |
| --- | --- |
| Job and level | Main job picture, abbreviation in parentheses, and actual level, with an effective level when synced. Optionally adds your subjob abbreviation and current level as text. |
| EXP / LP progress | Current EXP or LP and the amount needed to fill the bar. |
| TNL / LP needed | Points to the next level or merit; EXP buffer space at level 75. |
| EXP/HR | EXP per hour over the selected time period; changes to LP/HR in merit display. |
| Time to next level or merit | An estimate using the current pace. |
| EXP chain | Last confirmed chain and its bonus. |
| EXP chain timer | One local countdown from Phoenix's timing tables, marked with `~`; red by default below 10 seconds. Change Chain ending text under Appearance > Bar colors. Shows `--` before an observed chain or after the estimate expires. |
| Last EXP / LP reward | Last reported EXP or LP award. |
| Progress percent | Percentage filled. |
| Stored merit points | Unspent merit points and the client-reported capacity. |
| Merit points per hour | LP/HR divided by 10,000, independent of the displayed EXP/LP mode. |
| Merit points earned this session | Observed whole merit points earned; spending does not reduce this count. |
| Merit points before cap | How many more merit points you can store. |
| LP to next merit point | LP needed for the next conversion, or Spend merits when storage is full. |
| Time to next merit point | An estimate from LP/HR, or Spend merits when storage is full. |
| Goal progress | Remaining progress toward the selected level, session EXP, earned merits, stored merits, or buffer target. |
| EXP buffer | Current EXP buffer while viewing LP. |
| Session EXP / LP received | Reported awards in the displayed mode. |
| Session progress | Observed retained progress in the displayed mode. |
| Session time | Session duration, excluding manual pauses. |
| Average EXP / LP gain | Average reported award in the displayed mode. |
| Best EXP chain | Highest confirmed chain in the session. |
| Current gil | Gil you are carrying, including while paused. |
| Gil gained this session | Observed increases in your gil. |
| Gil spent this session | Observed decreases in your gil. |
| Gil change this session | Gil gained minus gil spent. |
| Gil/HR | Gil gained minus gil spent per hour after one minute of tracking. |
| Dedication | Whether the status is active, with time remaining when available. |
| Tracking status | Paused, collecting a rate, or capped state. |

Additional selectable fields cover EXP and LP progress/rates/totals independently, averages of recent gains, gains counted, Level Sync levels and level gap, food effects, EXP rings, and missed EXP reasons from normal game messages. These start disabled to keep the default bar compact. **Recent gains to average** under Tracking sets the number of gains to compare. **Recent EXP and LP** under Details shows the full breakdown, including the middle, lowest, and highest recent gains.

## Place the bar

Expand **Position and size** under **Display**, then choose **Below chat**, **Above chat**, or **Free placement**. Selecting Free placement unlocks movement and resizing, even if a saved layout was locked. Hold Shift to drag or resize the bar. Enable **Lock movement and resizing** afterward to hold it in place. It ignores movement while you type in chat.

Use **Bar height** directly below Placement to make the bar taller or shorter, from 12 to 120 pixels. The text size stays separate under **Appearance > Skin and text**. An attached bar fits the space outside chat without covering its text or border.

For either chat anchor, **Chat alignment > Left** uses **Starting point** to set the bar's left end in pixels from the left edge of chat. Its right end stays aligned with chat, leaving at least 120 pixels for the bar where possible. The starting point is limited automatically when chat becomes narrower.

Choose **Chat alignment > Center** to center a compact bar above or below chat. **Fit width to readouts** uses the space your visible readouts need at the height the bar can fit, up to **Maximum width**. Turn it off to set a fixed **Custom bar width**. The centered bar stays within the chat width and follows chat resizing. Switching back to Left restores your saved starting point. **Readout alignment** still controls the text inside the bar separately.

**Gap from chat** leaves space outside its border. The bar fits the available height on the selected side; it stays hidden if that side has no room. Keep-visible options hold its last drawn position and size while chat is closed, including a centered bar.

Under **Tracking > Visibility**, **Bar visibility** controls what happens when chat closes:

- **Hide with chat** hides when your main chat log closes, even in Free placement. Your other hide settings apply.
- **Keep visible when chat closes** keeps the bar up when chat closes. Your typing, expanded chat log, map, cutscene, game UI, and idle hide settings still apply.
- **Always visible** also keeps the bar up while typing, reading the expanded chat log, viewing the map, during cutscenes and NPC conversations, while the game UI is hidden, and before a session starts. Your other hide settings are saved for when you switch back.

**Hide while the chat log is open** starts off. Turn it on under **Tracking > Visibility** to hide the bar while reading the expanded chat log. The bar returns when you close it. Settings stay available, and tracking and timers keep running. **Hide while typing** remains a separate choice.

New or reset settings start with **Keep visible when chat closes**. Momentum also uses this default when no usable choice was saved. Your saved Hide with chat, Keep visible when chat closes, or Always visible choice is kept. The old placement-based setting still becomes Hide with chat for an attached bar, or Keep visible when chat closes for Free placement. Attaching or freely placing the bar afterward does not change your choice.

The last two choices keep the bar at its last drawn position and size when chat closes or its position becomes unreadable. It does not jump to an old Free placement position. If the client window becomes smaller, the bar moves or shrinks only enough to stay on screen. It follows the current chat position again when chat returns, without changing your saved anchor. Shift dragging or resizing the held bar switches to Free placement and keeps your edit.

Before a bar position is available, such as after loading or entering a new zone, the saved Free placement position is the fallback. A position is not carried into another zone or character. With readable chat bounds, the dock still needs enough space outside either chat border. **Hide with chat** uses the game's reported main chat window state; an unreadable state is not treated as a closed window.

`/momentum hide` and `/momentum show` still work when Sample preview is off. Sample preview remains available, and closing chat does not close the settings menu. Tracking, alerts, and EXP chain, food, Dedication, EXP ring, and Dynamis timers keep running while the bar is hidden.

**Free placement** preserves the visible size and position and turns snapping off, so dragging near chat keeps the bar free. Drag the right edge for width and the bottom edge for height. Above chat, use the outer top edge to change height while keeping the anchor. Dragging the right edge of an attached bar detaches it. **Fit width to readouts** uses the space the visible readouts need, up to **Maximum width**; turn it off for a fixed **Custom bar width**.

The bar lets mouse input pass through unless you hold Shift to move or resize it. **Hide while typing** is on by default and can be turned off. It reads the game's chat bounds without moving or resizing the chat window.

Enable **Snap to chat when dropped nearby** to attach the bar when you release it within 18 pixels of either chat edge's dock. The nearer edge wins. Free bars are kept on screen when the client size changes. Set **Lock movement and resizing** after placing it.

When the text will not fit, the bar shows `...`. Hide less useful readouts, shorten labels, use short numbers, or make the bar wider. Hover a readout to see its full value and explanation; hover the overflow marker for the hidden readings and their full values. Hovering keeps the bar click-through. Holding Shift to move it or typing in chat suppresses hover help.

The settings preview stays visible while you scroll. Its fit feedback uses the actual bar width, including the detected chat width when anchored. A settings panel that is narrower than your bar does not mean the bar itself is out of room.

## EXP, LP, and rates

With **Bar mode** set to **Automatic**, **Show EXP or LP** controls the progress readings. Its **Automatic** choice uses the client's EXP/LP mode and follows overflow into LP at the full level-75 EXP buffer. Choose EXP or Limit points (LP) here to hold those readings without switching layouts. Manual EXP and Merits bar modes choose their matching readings for you. These choices never change the character's gameplay mode.

Under **EXP/HR time period**, choose the last 5, 15, or 30 minutes, or the whole session. The session begins when progress or a reward is observed. Rates wait for one minute of session time before appearing. A break with no new rewards lowers the rate; pause the session if you want to exclude a break.

Under **Rate calculation**, **EXP/LP received** measures awards reported by the server, including EXP items. **EXP/LP kept** measures retained progress, including losses and recovery. At a cap, reported rewards may exceed retained progress. Unknown values display as `--`; estimates use `~`. The main EXP/HR readout follows the displayed mode; EXP/HR (always) and LP/HR (always) let you show both at once.

Monstrosity uses a separate progression system and is not tracked as normal job EXP.

One merit requires 10,000 LP. Stored-merit capacity comes from the client. With full merit storage, LP can fill to 9,999 but cannot convert into another merit point. The next-merit readouts show **Spend merits** until space is available. Stored points, free slots, LP progress, session merits, LP/HR, and merit estimates can all appear alongside EXP.

A stored-merit goal changes when you spend merits; a session-merits goal counts observed merits earned in that session. LP held at the start can help earn the first point. Spending stored points does not subtract from session earnings or count as an LP loss. Unobserved changes during a reload, zone transition, or pause are not reconstructed. Other goals cover a target level, session EXP earned, or current EXP buffer. ETAs use a matching EXP or LP rate and remain estimates. At level 75, the EXP bar shows the buffer instead of promising level 76.

Chain bonuses follow Phoenix's rules: 20%, 25%, 30%, 40%, then 50% for chain 5 onward. Phoenix chooses the next-chain window from the defeated monster's EXP level. After an observed chain reward, Momentum starts one local countdown using those tables. The reward packet does not identify the monster's level, so the addon uses the shortest applicable window when that level is unavailable. The actual chain can remain open longer. The next monster must still qualify.

The single countdown is marked with `~` because it starts when the reward reaches your client. It shows `--` before an observed chain or when the estimate expires; that is not proof that the server chain ended. An ordinary reward without a chain number cannot start the timer because it may come from a monster that does not qualify. Zoning and other observation gaps discard old timing.

## Gil

Open **Display > Add readout > Gil** to add Current gil, Gil gained this session, Gil spent this session, Gil change this session, or Gil/HR. All five start off and work in every bar mode. Arrange them and set labels, dividers, and colors like any other readout.

Gil tracking uses changes in the gil you carry. Trades, delivery box transfers, shops, rewards, and fees all count when they change that balance. These wallet totals do not estimate item value. Farming separately offers **Gil from mobs** and manual estimated item values; neither changes the wallet calculation. Dynamis currency remains a separate item count.

**Gil/HR** uses gil gained minus gil spent, so it can be negative. Its own clock starts with the first observed gil change and needs 60 seconds before showing a rate. Time while paused, unloaded, or waiting for your inventory does not count. The EXP/HR time-period setting does not change Gil/HR.

Pause keeps your current gil up to date but leaves paused changes out of session totals. Reset clears gil gained, spent, change, and Gil/HR while keeping your current gil. Gil totals are saved with your EXP/LP session. On reload or after an inventory reload, Momentum starts from the newly loaded balance without counting it as a gain or loss. It does not reconstruct changes it missed. Unknown current gil shows `--`.

## Farming

Choose **Bar mode > Farming** for its compact starter layout, or add its individual readings under **Display > Add readout > Farming** in any mode. Changing the display never starts a new session or stops collection. Farming keeps its own saved layout, with the same ordering, labels, dividers, colors, and alignment controls.

**Items received** counts individual treasure items actually awarded to you. It includes normal monster loot, crystals, seals, and normal chest or coffer loot sent through the treasure pool, including when solo. It does not count another player's award, a failed award, or an item lost from the pool. Buying, trading, crafting, moving items between bags, fishing, HELM, chocobo digging, and Steal do not add to Farming totals. Some quest rewards bypass the treasure pool and are not counted.

**Pool drops seen** is separate: it counts new items your client saw enter the treasure pool, including loot won by other players. Loading into a pool with existing items does not count them as newly found drops. If one of those existing items is later awarded to you, it can count as a new personal receipt. Items missed while unloaded or outside observation are not reconstructed. Unknown item metadata is not guessed from inventory changes.

**Farming time** starts with the first confirmed personal treasure receipt, even when no EXP is earned. All item rates use that shared farming time. **Items/HR** and watched-item rates appear after 60 seconds. Paused, offline, and unavailable time do not count. Time since the last item uses the same farming clock. Gil/HR retains its separate first-wallet-change clock and net-gil calculation.

| Optional readout | What it shows |
| --- | --- |
| Items received this session | Individual treasure items awarded to you. |
| Items/HR | Personal items received per hour of farming time. |
| Farming time | Observed, unpaused time since the first received item. |
| Time since last item | Farming time since any item was last received. |
| Watched item received | The selected item's name and received quantity. |
| Watched item per hour | The selected item's rate over your farming time. |
| Time since watched item | Farming time since the selected item was last received. |
| Farming item goal | Progress toward the selected quantity or stack goal. |
| Treasure pool drops seen | Newly observed pool items, separate from personal receipts. |
| Gil from mobs | Normal gil awards from defeated monsters, separate from all wallet changes. |
| Estimated loot value | Received quantities multiplied by your manual unit prices. |
| Estimated loot value per hour | Estimated item value divided by farming time. |

Under **Farming > Watched items and goal**, search by item name or number and choose an item. **Watch this item** adds it to the wanted-item list. Choose an item goal or stack goal; stack goals use the selected item's stack size from the client. Zero turns the goal off. Enabling a goal or choosing a different target does not replay a goal alert for old receipts. **Use item goal for the Farming bar fill** fills only the Farming bar; other modes keep their normal fill.

**Items received** lists quantities, item rates, and time since the last receipt. Filtering this list changes only what is shown, not your totals. **Recent items** lists recent personal receipts. **Copy farming summary** copies the recorded item and gil breakdown. Farming follows the existing current character and job session. Reloading can resume those saved totals, without counting offline time or inventing missed drops. Shared layouts share preferences and appearance only; each character retains its own records.

Under **Estimated loot value**, enter a price per individual item and choose **Save item price**. Changing a price updates the estimate for that item's whole received quantity this session, including earlier drops. **Clear item price** removes that estimate and keeps the item count. Estimates use `~` and include only priced items. They are gross estimates of received loot, not an AH price feed or guaranteed sale proceeds. Unpriced items are not assumed worthless. Selling received loot changes your wallet separately, so estimated loot value is never added to net gil as profit.

Open **Alerts > Farming** for wanted items received, the selected item goal, and low bag space. All start off. Choose notices, sounds, volume, and time between alerts using the existing controls. Under **Farming > Gil and bag space**, choose the bag and free-slot threshold. Low-space warnings use only your current Inventory, Mog Satchel, or both. They fire when a bag crosses from above the threshold to the threshold or below; enabling the alert with an already-low bag does not replay a warning.

Pause excludes new Farming receipts, pool totals, mob gil, and farming time until you resume. It does not add paused drops afterward. Reset session clears these session statistics and rates while preserving live pool context for future awards. Current bag counts, active EXP chains, food, Dedication, EXP ring recast, and zone and event timers keep updating. Event-specific drop totals remain attached to their event run and keep their existing pause/reset behavior.

## Inventory and Mog Satchel

Open **Display > Add readout > Storage** to add **Inventory slots**, **Inventory free slots**, **Mog Satchel slots**, or **Mog Satchel free slots**. They start off and work in every bar mode. Arrange them and choose labels, dividers, and colors like any other readout.

The slots reading shows used space and capacity, such as `Inventory 56 / 80`. The free reading shows how many slots are left. Each stack takes one slot, regardless of how many items are in it. Capacity follows your character's unlocked space.

Only your current character's Inventory and Mog Satchel are tracked. Unknown or loading amounts show `--`. Counts keep updating through session pause and reset, and changing characters clears the old values before reading the new character's bags. These are current slot counts, not session totals or item lists.

To center these and your other readouts in a long bar, choose **Display > Position and size > Readout alignment > Center**. For a fixed width, choose **Free placement** or set **Chat alignment** to **Center**, then turn off **Fit width to readouts** and adjust **Custom bar width**. Chat alignment controls where the bar sits above or below chat separately.

## Dynamis

Open **Dynamis** for the current run, options, objectives, drops, treasure pool, wanted drops, and saved runs. **Track Dynamis runs** and **Switch layouts in Dynamis** start on. With **Bar mode** set to **Automatic**, entering any of Phoenix's ten Dynamis zones uses your Dynamis layout and leaving restores your regular layout. Manual modes stay selected across zone changes.

Choose **Dynamis** from Bar mode, or **Use Dynamis bar** under Dynamis options, to arrange its readouts with the usual Display controls. Select EXP, Merits, or Automatic from Bar mode to switch back. Switching bars leaves the run and its timers alone.

**Time left** comes from the end time on your Perpetual Hourglass. Time extensions update that end time automatically; they are not added twice. The hourglass can restore the timer and total extension minutes after a reload or late join, but it cannot tell Momentum which extension monsters were defeated. **Extensions seen** counts extension messages received while tracking. Without a readable hourglass for the current zone, the timer stays `--`.

When server time is not available yet, Momentum uses your computer clock and marks the Dynamis countdown with `~`. It switches to server time when available.

**Currency and drops** separates **Found**, which counts drops seen in the zone's treasure pool, from **Received**, which counts items awarded to you. Currency totals use singles: a hundred-piece counts as 100. You can also show each nation's currency, actual single and hundred-piece counts, personal currency and relic armor, and Currency/HR. Trading or moving items between bags does not count as a drop. Currency/HR uses observed currency over elapsed time since tracking started or the totals were cleared; offline gaps can lower the rate on a partial run.

**Objectives and time extensions** lists the zone's goals and observed boss weakening. **Monsters defeated** counts deaths your client saw. It is not a count of monsters or waves remaining in the whole zone. Unseen deaths and unconfirmed objectives stay unknown. A late join, reload, or gap can leave the run marked **Partial run**: drops and deaths before tracking or while offline are missing. The totals still show what Momentum actually observed. Support job restriction and Weakness follow your current effects. **Zone clear** shows whether you own the clear key item, which may be from a previous run.

**Treasure pool** lists items waiting to be lotted or passed. When the drop was observed, its remaining time is approximate. An item can leave sooner once players finish lotting and passing, and an old item loaded from the pool may have no known countdown. Momentum never lots or passes for you.

Under **Wanted drops**, select jobs for relic armor, relic armor -1, and accessories, or search for individual drops by name, job, or item number. Selecting a wanted drop does not enable an alert by itself. Open **Alerts > Dynamis** and enable the notices or sounds you want. Time warnings offer 10, 5, and 1 minute choices; treasure pool warnings have their own threshold. Extension, wanted-drop, clear, and support job alerts are separate. All start off. A reload does not replay old drop alerts, and **When to mute alerts** still applies.

**Pause session** and **Reset session** affect EXP, LP, and gil collection. Dynamis timing, drops, objectives, and totals keep running. **Clear run totals...** on Dynamis is a separate action with confirmation. It clears counted drops, kills, and the currency rate while preserving the hourglass, time extensions, objectives, status effects, and treasure pool. **Copy run summary** copies locally; it does not send chat.

**Dynamis run history** keeps records for this character, with separate found and received totals and a partial-run label where needed. **Dynamis runs to keep** under Dynamis options ranges from 1 to 100 and starts at 30. Select a saved run to copy its summary. Records and the current run are saved every 30 seconds when changed, on zone changes, and on normal unload. An unexpected crash can lose the last unsaved interval.

The optional **Next Dynamis entry** readout shows the recorded 72-hour lockout from a successful registration. Phoenix applies that lockout to the whole account. **Events > Account timers** can include registrations observed on your grouped characters on this computer. Unobserved registrations, activity on another computer, other entry requirements, and GM changes cannot be checked. **Lockout ended** means this recorded timer ended, not that entry is guaranteed. Without an observed registration, it stays `--`.

## Assault, Limbus, and battlefields

Choose Assault, Limbus, BCNM, KSNM, or ENM under **Bar mode** to arrange that mode's saved readouts. Each keeps its own order, labels, dividers, colors, and alignment. In Automatic, **Switch event layouts in Automatic** under **Events > Event tracking options** follows an observed event and restores the previous layout on exit. Manual choices keep their layout while tracking continues in the background.

**Events** contains the current run, observed objectives, treasure, entry items, stored balances, cooldowns, wanted drops, a Phoenix fight reference, and saved history. The reference follows the pinned Phoenix source, including its loaded overlays. It does not prove that every fight is enabled by the deployed server's settings or that every entry requirement is satisfied.

**Time in zone** and **Current zone** are optional readouts under **Add readout > Session** in every mode. Time in zone begins at an observed zone entry. When Momentum loads during a visit, `~` marks the part observed since loading. EXP session pause and reset do not stop the visit timer.

Assault currently covers Phoenix's five Private Second Class missions. The objective text describes the actual goal. Death counts include only observed required enemies; they do not invent a remaining count after missed kills. Rune of Release readiness, points awarded, and reporting the mission are separate stages. The reward shown by Phoenix already includes its entry credit, so it is not added twice.

Limbus covers the fourteen legacy routes. Its readings include the route, last identified floor and objectives, time extensions, Ancient Beastcoins, upgrade materials, chips, and trophy drops. Your observed position or a known enemy death can identify a floor; the reading may lag behind after moving. Using a vortex alone does not confirm the next floor. Coins found in the pool and coins awarded to you are separate totals. Carried coins and coins stored with Sagheera are separate again. Hidden random targets, unopened chest contents, and unobserved progress stay unknown.

BCNM, KSNM, and ENM use the remaining duration from the native battlefield countdown. After a missed entry or reload, a validated saved timer may be restored. Otherwise time stays unknown until a native update arrives.

Assault starts an estimated countdown marked with `~` when Momentum sees successful Runic Seal registration followed by the matching mission entry. It counts the time spent in the entrance cutscene and adjusts to later remaining-time warnings. If Momentum is still starting or misses registration, Assault uses a valid saved timer or waits for a warning. The countdown keeps running after the Rune of Release is ready and clears when the run ends.

Limbus waits for a zone-specific remaining-time notice, such as one from opening a gate or using a time crate. A route that sends neither may show `--` for the whole run.

An active event layout uses its countdown for the bar's time fill. With bar text hidden, hover the bar to read the time and its explanation. Estimates still use `~`, and missing time stays `--`.

Fight-specific objectives follow Phoenix's rules. A death count is not always a count of enemies left: some enemies return, reinforcements appear later, and some deaths do not produce a reward crate. Crate readiness, opening the crate, and the reported result remain separate. Run history distinguishes confirmed results from incomplete observations. ENM EXP and LP readings count rewards actually received; the fight reference lists potential rewards separately.

Stored currency and seal balances are **last observed** values from ordinary game updates. Open the game's Currencies menu or speak to the relevant NPC to refresh information normally. Momentum does not send requests, open menus, trade items, or interact with NPCs for you. Moving items between bags does not count as a new drop. Existing pool items seen on loading do not become newly found treasure.

**Stored Beastmen's Seals** and **Stored Kindred's Seals** show your last confirmed balances with Shami. Talking to him or depositing seals reads the totals from his normal dialogue. Buying an orb or withdrawing seals changes the stored total only after the game confirms you received the item. Cancelling or a failed transaction leaves it alone. The separate **Beastmen's Seals in Inventory** and **Kindred's Seals in Inventory** readouts count only the Inventory bag, excluding other bags and seals held by Shami. An unknown balance stays `--`; a confirmed empty balance shows `0`.

Alert choices are under **Alerts > Assault and battlefields**. **Assault or battlefield time running low** can warn when a known countdown crosses the selected time, including after a reload. Time, objective, result, extension, wanted-drop, and cooldown notices are optional and start off. Choose items under **Events > Wanted event drops** for **Wanted Assault or battlefield drop**. Loading, restoring old state, or enabling an alert does not replay earlier milestones. The existing mute and sound settings apply.

EXP session reset and pause leave event time, objectives, drops, and entry-item timers running. A layout change does not start, finish, or reset a run. Event history is kept per character, saved when changed at intervals and on normal unload, with incomplete runs marked accordingly.

### Entry cooldowns and account groups

Phoenix starts an **ENM next-key-item timer when the entry key item is obtained**. It is separate from possessing a usable key item and from completing a fight. Several ENMs share the same entry item, so their cooldown is shared by that item group. The tracked source default is five days, but a ready timestamp received from the normal timer NPC takes priority. A locally observed acquisition uses an estimate until that timestamp is known.

Under **Events > Entry cooldowns**, **ENM wait on bar** chooses the shared group shown by **Next ENM key item**. **Current ENM** follows the active fight; choose a named group to keep its wait selected outside the fight. An unknown wait stays `--` instead of showing that every ENM is ready.

Phoenix starts the **Limbus timer on battlefield entry**, when the entry key items are consumed. The current wait is 71 hours per character before another Cosmo-Cleanse. Speak to Sagheera to refresh a timer recorded before the update. The readout does not guarantee other entry requirements are met.

Phoenix enforces the **Dynamis cooldown account-wide** and starts it at successful registration, even if you never enter afterward. The existing **Next Dynamis entry** readout displays an observed timer. Unknown registrations and activity on other computers cannot be reconstructed.

Under **Events > Account timers**, use the same **Account group** on characters belonging to one account to share recorded timers on this computer. Use any short nickname; no account login or password is needed. Leave it blank to keep records separate. **Share Dynamis timer** shares its observed account cooldown. **Share Limbus reminder** offers a separate **Limbus account reminder** readout across the group. The latter is a local reminder, not a claim that Phoenix currently enforces Limbus account-wide.

The latest recorded deadline follows your account group as you switch between characters. Account timers load when Momentum starts, when you switch characters, or when you change the group. The countdown keeps running without re-reading the file, and a newly observed entry updates the saved time.

These are recorded timers, not an account query. Another character's unobserved activity, GM changes, or play on another computer can make them incomplete. A finished countdown means the recorded wait ended, not that entry is guaranteed. Account groups are character preferences and are not copied by appearance profiles or shared layouts.

## Sessions

The **Session** page separates reported EXP and LP, net progress, EXP lost, recovery, and other adjustments. It also includes gil gained, gil spent, net gil change, and Gil/HR in **Current session** and **Copy summary**. Unknown values show `--`, and zero remains zero. Recovery is tracked from observed death and revival; a gain that cannot be matched to a reward or recovery remains an adjustment.

**Pause session** stops collecting session rewards, progress, gil changes, and elapsed time until you resume. Current EXP, LP, stored merits, and gil keep updating. Inventory and Mog Satchel space stay live too. **Reset session** is always available at the top of settings. One click saves the previous record and starts a new session. EXP/HR, LP/HR, Gil/HR, and Next clear until the new session has enough data. Reset also clears gil gained and spent and switches sample previews back to live readings. Your current EXP, LP, stored merits, gil, bag counts, and layout are kept. **Copy summary** on Session copies the displayed breakdown to the clipboard.

Pause and reset leave active EXP chain, food, Dedication, and EXP ring recast timers running toward their original end times. They also leave zone visits, event timing, objectives, event-run drop totals, and entry waits alone. Farming session items and rates follow the session controls, separately from event-run drops. They do not restart expired timers. The current chain can advance when another qualifying reward arrives, including while paused; the session's best chain starts over on reset and does not increase while paused. Warnings keep following their timers, subject to **When to mute alerts**. Pausing does not stop an effect from wearing off or a ring from becoming ready in the game. Death, zoning, missing data, and other real observation gaps can still clear or hide a timer when it is no longer reliable.

**Resume this character and job after a reload** is on by default. Reloading restores observed totals and recent samples, excludes offline time, and establishes a fresh progress baseline. It does not reconstruct rewards missed while Momentum was unloaded. Chain timing waits for a newly observed chain reward instead of restoring an old countdown. Zoning and other gaps also clear the comparison baseline.

Under **Current session**, enter a **Current session name** and choose **Rename current session** to name this run. **Save current session** saves your current totals and keeps tracking. **Saved sessions** lists other records separately. Choose one, enter a **Session name**, and use **Rename selected**, or delete it after confirmation. History records the job, date, elapsed session time, EXP/LP totals, net progress, merit points gained, and best EXP chain. **Sessions to keep** is adjustable from 1 to 100 under **Saved session options**. Session preferences are separate from appearance profiles.

Records are saved every 30 seconds and on normal unload in `config/addons/momentum/sessions-<character ID>.json`. An unexpected client crash can lose the last unsaved interval. Corrupt or conflicting history files are preserved and reported instead of silently overwritten. Separate characters use separate files.

Normal saves reuse unchanged history records and update the current session. The file format and **Sessions to keep** options stay the same. Large histories still need more disk work than small ones.

## Phoenix status and planning

The **Details** page shows **Level Sync is off** when sync is off. While synced, it shows your actual and synced levels and their level gap. Your rate uses the EXP you actually receive or retain, including any applied penalties.

The optional **Level Sync estimate** section starts closed. Choose a **Level Sync level** and **Estimated players online** to calculate a possible penalty. Phoenix uses actual main-job level minus effective level. A fresh calculation returns zero for a gap of ten or fewer. Above ten, the entire gap is multiplied by the sampled population-tier rate, rounded down, and capped at 50 percent. The tier rates are 0 below 500 sessions, 1.5 from 500, 2 from 1,000, and 2.5 from 2,000.

Phoenix stores the applied penalty on the character. Its population tier and effective level can change without immediately replacing that stored amount. Normal client data does not expose the stored amount, so Momentum does not show it or alert on changes to it. The manual calculator is an estimate, not your current applied penalty. This penalty changes the EXP bonus modifier, not necessarily that percentage of the final award.

Server no-EXP notices identify an out-of-range recipient or a sync target that is dead or too far from the defeated monster. A missing reward alone does not establish either cause.

Momentum uses client state and normal game packets only. It will never require a server module, custom server data feed, or server commands.

## Rings, food, and Dedication

**EXP rings** under Details uses Phoenix's ring definitions and readable inventory data for charges, recast, and the wait after equipping. A finished recast does not guarantee that all equipment or other use requirements are satisfied. The addon never equips or uses an item.

Food and Dedication durations are shown only when the client supplies usable timers. Food names require an observed successful item use followed by the food effect. An effect already active at load can have an unknown source. Dedication's remaining bonus EXP is not exposed by normal client data and is not tracked.

Under **Display > Add readout > Buffs**, choose **Dedication status and timer** to track the buff and its available countdown. Older layouts that enabled the removed bonus EXP reading switch to this buff reading. Your other readouts and display choices are kept.

## Alerts

On the **Alerts** page, open the group you want:

- **Food:** food wearing off or ending soon.
- **EXP chains:** the EXP chain timer running low.
- **Dedication:** Dedication wearing off.
- **EXP rings:** a ring's recast finishing.
- **Levels and merit points:** levels, merit points, goals, and nearly full merit points.
- **Missed EXP:** reasons Phoenix gives for missed EXP through normal game messages.
- **Dynamis:** time running low, time extensions, wanted drops, treasure pool timing, clear key items, and support job unlocks.
- **Assault and battlefields:** time running low, extensions, objectives, wins, losses, wanted drops, and observed entry waits.
- **Farming:** wanted personal items received, an item goal reached, and low Inventory or Mog Satchel space.

These groups start closed and remember whether you leave them open or closed. Each heading shows how many alerts are on, such as **Food (2 on)**. An alert with both notice and sound counts once. Opening a group does not turn its alerts on. For each alert, check **Show notice**, **Play sound**, or both. Leave both unchecked to turn it off. A sound alert also needs a selected sound file. **Food effect wore off** has only **Play sound**. EXP chain warnings based on the local timer are labeled as estimated.

Each sound alert has its own **Sound** and **Sound volume**. Warning times or amounts appear with the alerts that use them. Alerts other than **Food effect wore off** also have **Time between alerts** and a **Test notification** button to try your choices. Food effect wore off uses **Play** and plays once per confirmed end message. Notices briefly show a small marker and border highlight inside the existing bar. Hover the marker for the notice; your readings and progress rail stay visible. **When to mute alerts** covers paused sessions and events. Simultaneous alerts produce at most one sound per second.

All new events start off. Initial state, reloads, zoning, death, and enabling an option do not produce inferred milestone alerts. Chain warnings use the local estimated countdown. Dedication removal follows the game's effect-end message; it does not prove that duration expired naturally.

## Food notification

Open **Alerts**, expand **Food**, and check **Play sound** under **Food effect wore off**. This is off by default. Choose a sound from the list, set the volume, and use **Play** to try it. The Play button works while the alert is off. **Food effect ending soon** is a separate alert in the same group, based on the time left on your food effect.

The archive includes **FF VII Save.mp3** and **FF IX Moogle.mp3**. To use your own sound, put an `.mp3` or `.wav` file in `config/addons/momentum/sounds/` and click **Refresh**, then select it for the alert. **Alerts** shows the permanent folder without opening a tooltip. **Copy sound folder path** copies its full location so you can paste it into your file manager.

Keep custom audio out of `addons/momentum/sounds/`. That folder comes with the addon and can be replaced during an update. If a selected custom sound is there, its warning offers **Copy to permanent folder**. This saves a copy with the same filename, keeps the original in place, and leaves your alert selection unchanged. It never overwrites an existing file. If that name is already taken, Momentum says a permanent file exists and keeps using the addon copy. It cannot tell you that the two files are identical. Give one file a different name, press **Refresh**, and select the intended sound if they are different. Refresh and reopening the menu keep recognizing existing permanent files. Copying happens only when you press the button, not during startup or playback.

Custom filenames support Unicode. If a sound fails, other working sounds can still play, but the failed file stays blocked from automatic retries. Use **Play** to try it again after fixing the file, or **Refresh** to check your sound files again.

Custom audio is user data. Momentum never deletes it or overwrites an existing sound file. Addon updates must leave `config/addons/momentum/sounds/` untouched.

The full filename stays saved for food and other alerts. If an older version shortened a saved filename, select the full name again. A bundled sound takes priority over a custom file with the same name. The bundled Square Enix sound assets are not covered by the addon's GPL license.

The notification plays once after the server reports that your active food ended. Food removal with a status message can also trigger it, so it does not prove the food expired naturally. Ordinary death, loading, zoning, turning the option on, and simply losing an icon stay quiet. A missed or stale message does not produce a delayed alert.

Sound playback stays local. A file that cannot open or play leaves a message in settings; it does not stop EXP tracking. Pick a different file or press Play to retry.

Momentum's bundled sound player handles playback outside the game. A small launcher starts it in the background. Choosing a file does not open it; playback starts when you press **Play** or a chosen sound alert fires. Keep both sound components with the addon, so replace the whole `momentum` folder when updating. Your MP3/WAV files and volume choices stay in the same settings.

## Appearance and previews

Choose Phoenix, Classic FFXI, Original FFXI, XI View, Minimal, High contrast, Ember, Mint, Lavender, or Colorblind safe under **Appearance > Skin and text**. Select **Classic FFXI** to apply its updated blue-and-gold colors. **Original FFXI** and **XI View** use a compact stock window background. With **Show border** on, square corners use the stock frame and rounded corners use an outline that follows the bar's shape. In **Thin line** mode, Original FFXI uses the stock gauge and XI View uses the installed overlay gauge. If the XI View gauge is unavailable, Momentum uses the stock gauge. If the stock gauge is also unavailable, the progress line uses its regular drawing.

Use **Bar font** and **Settings font** to pick independently. **Match bar** follows the bar font choice for settings and tooltips. **Original FFXI** uses the base game's lettering, and **XI View** uses your installed XI View lettering. When XI View is unavailable, Momentum tries Original FFXI and then Ashita. The usual font choices and separate size controls are available with any skin. The font controls show the size currently drawn and any fallback. Client fonts in settings use the closest multiple of 16 screen pixels to keep the letters sharp.

**Sharp client text** draws Original FFXI and XI View directly from their artwork on the bar. It starts on and fits the letters above the progress line. For a sharper 16-pixel look, try **Bar height** at 22 and **Bar text size** at 16. Momentum uses scalable text when the bitmap cannot fit or load. The bitmap letters already have a shadow. **Text shadow** adds a shadow to scalable bar text.

Momentum reads Original FFXI artwork from the game and XI View artwork from your configured Pivot overlay. After installing or changing XI View, reload Momentum. Generated fonts are cached locally in `config/addons/momentum/cache/client-fonts/`. The release archive excludes client artwork and generated font files.

Set **Bar value color** and **Bar label color** under **Appearance > Skin and text**. To color one value, select its readout under **Display** and turn on **Use a separate value color**. **Bar colors** has the chain and countdown warning colors.

Phoenix uses burgundy panels, warm white text, and red accents. Bar colors and window colors can be changed separately. The skin reads Custom after you edit its colors. Choosing the skin again restores its palette. Older Classic FFXI colors stay saved until you select Classic FFXI again.

**Bar background opacity** adjusts the backdrop. You can set the progress and border opacity with their own color controls. **Corner roundness** shapes the bar with either regular or client artwork. **Progress style** chooses **Thin line** or **Full background**. Dynamis and event layouts use their run timer for progress. The fill stays empty when the run or its time is unknown. Job pictures use artifact head item pictures from your installed game client.

The fixed preview has **Live** and **Sample** choices. Sample changes only the settings preview, with EXP, merits, Farming, Dynamis, Assault, Limbus, BCNM, KSNM, ENM, capped, paused, and unknown states available. The expandable preview options include a narrow-width test. **Show sample on game bar** is a separate choice that replaces the visible game-bar numbers with a marked sample while live tracking continues in the background. Turn it off to return the game bar to your character.

## Profiles and saving

Changes save after the active edit finishes. **Undo** restores up to eight previous edits during the current addon run. Section and layout resets are available in settings. Resetting Display in an event mode restores its own starter. Resetting Events clears its layout settings without replacing your saved EXP and Merits readouts. Your chosen Bar mode still applies. These settings actions are separate from **Reset session**.

On Profiles, **Reset...** offers only **Reset layout**, which asks for confirmation and keeps your named profiles and session history.

Save a profile to keep the bar layout, tracking choices, and appearance. Profiles keep every mode's readout positions, labels, dividers, and colors. A profile does not contain session totals, character progress, account grouping, the open settings page, or preview mode.

Loading a profile also restores its saved Bar mode. Job profiles keep the manual Bar mode you selected.

**Job profiles** applies a saved profile when you change main jobs on that character. Logging back in or returning from another character keeps your latest saved layout instead of reloading an older job profile. **Use one layout for all characters** uses a common appearance file; job profiles are inactive while sharing is enabled. Session records stay separate. Turning sharing off copies the current shared appearance to the active character's own settings.

The shared layout loads when Momentum starts, when you switch characters, and when you change the sharing option. Layout edits save normally, without polling the shared file while you play. Turning sharing off keeps the current layout for that character; your other characters keep their own saved layouts.

If a shared save fails, Momentum reports it and keeps the pending edits while you switch characters. It retries at the normal interval. Keep Momentum loaded until the save succeeds; changes that cannot be written are still at risk if the client closes.

All persistent files are under `config/addons/momentum/`:

- Ashita manages the character's settings files.
- `profiles.json` holds named profiles.
- `shared_layout.json` holds the shared layout and whether sharing is enabled.
- `sessions-<character ID>.json` holds that character's session records.
- `dynamis-<character ID>.json` holds that character's current Dynamis run, run history, and observed registration.
- `events-<character ID>.json` holds that character's Assault and battlefield history, recorded entry waits, and last observed balances.
- `account-cooldowns.json` holds observed Dynamis timers and Limbus reminders for the local account groups you choose.
- `sounds/` holds your own sound files.

Corrupt profile or shared-layout files are left unchanged and an error is shown in chat. Session, Dynamis, and event files also detect changes made outside Momentum instead of silently replacing them. Back up the folder and unload Momentum before editing these files by hand.

## Commands

| Command | Action |
| --- | --- |
| `/momentum` | Open or close settings. |
| `/momentum show` / `/momentum hide` | Show or hide the bar. |
| `/momentum lock` / `/momentum unlock` | Lock or unlock movement and resizing. |
| `/momentum dock top` / `/momentum dock bottom` | Attach above or below chat. Plain `dock` keeps the last selected edge. |
| `/momentum free` | Unlock movement and resizing, keep the current rectangle, and turn off anchoring and snapping. |
| `/momentum dockinfo` | Show detected chat bounds for troubleshooting. |
| `/momentum pause` / `/momentum resume` | Pause or resume session collection. |
| `/momentum reset` | Save the previous session and start a new one. |
| `/momentum undo` | Undo the last saved layout edit. |
| `/momentum preview` | Toggle sample numbers on the movable bar. |
| `/momentum mode auto` / `exp` / `merits` / `farming` / `dynamis` / `assault` / `limbus` / `bcnm` / `ksnm` / `enm` | Choose the bar mode. `lp` also selects Merits. |
| `/momentum divider " / "` | Set custom divider text. |
| `/momentum order rate progress remaining` | Move the listed readouts to the front in that order. |
| `/momentum profile save My Layout` | Save a named profile. |
| `/momentum profile load My Layout` | Load a named profile. |
| `/momentum profile delete My Layout` | Delete a named profile. |

Common order IDs include `job`, `progress`, `remaining`, `rate`, `eta`, `chain`, `chain_time`, `last`, `percent`, `merits`, `merit_rate`, `goal`, `buffer`, `session`, `net`, `elapsed`, `average`, `best_chain`, `dedication`, and `status`. Use the Display list to arrange every available readout without typing IDs.
