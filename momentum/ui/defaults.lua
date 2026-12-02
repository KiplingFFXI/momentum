local theme = require('ui.theme');
local defaults = {};

defaults.READOUTS = {
    { id = 'job', name = 'Job and level', label = '', enabled = true, help = 'Shows your main job, normal level, and synced level while Level Sync is active. Select this readout to add your subjob and its current level.' },
    { id = 'progress', name = 'EXP / LP progress', label = '', enabled = true, help = 'Shows your current EXP or limit points (LP) and how much you need for the next level or merit point. Choose which one to show in Tracking.' },
    { id = 'remaining', name = 'TNL / LP needed', label = 'TNL', enabled = true, help = 'Shows the EXP needed for your next level, or the LP needed for your next merit point. At level 75, EXP shows how much room is left in your EXP buffer.' },
    { id = 'rate', name = 'EXP/HR', label = '', enabled = true, help = 'Shows your EXP per hour over the time period chosen in Tracking. It changes to LP/HR when the bar shows limit points. Choose EXP/HR (always) or LP/HR (always) to show one of these all the time.' },
    { id = 'eta', name = 'Time to next level or merit', label = 'Next', enabled = false, help = 'Estimates how long it will take to fill the EXP or LP bar at your current rate. -- means Momentum does not have enough information yet. Spend merits means you must spend a stored merit point before earning another.' },
    { id = 'chain', name = 'EXP chain', label = 'Chain', enabled = true, help = 'Shows the last EXP chain number and its bonus. The chain may have ended since that reward.' },
    { id = 'chain_time', name = 'EXP chain timer', label = 'Next chain', enabled = false, help = 'Estimates the time left to earn the next EXP chain using Phoenix rules. ~ means the timer is estimated, and the chain may last longer.' },
    { id = 'last', name = 'Last EXP / LP reward', label = 'Last', enabled = false, help = 'Shows the last EXP or LP reward. When your EXP or LP is capped, the reward can be larger than the amount you keep.' },
    { id = 'percent', name = 'Progress percent', label = '', enabled = false, help = 'Shows how full your EXP or LP bar is, as a percentage.' },
    { id = 'merits', name = 'Stored merit points', label = 'Merits', enabled = false, help = 'Shows your unspent merit points and how many you can hold, such as 3 / 10. Every 10,000 LP earns one merit point when you have room for it.' },
    { id = 'merit_rate', name = 'Merit points per hour', label = 'Merits/hr', enabled = false, help = 'Shows how many merit points your LP/HR is worth. For example, 12,500 LP/HR equals 1.25 merit points per hour. This also works while the main bar shows EXP.' },
    { id = 'goal', name = 'Goal progress', label = 'Goal', enabled = false, help = 'Shows what is left to reach the goal you chose in Tracking. Time left is an estimate based on your EXP/HR or LP/HR.' },
    { id = 'buffer', name = 'EXP buffer', label = 'Buffer', enabled = false, help = 'Shows your current EXP and the amount needed to fill your EXP bar, even while tracking merit points. At level 75, this is your EXP buffer. -- means the amount is not known yet.' },
    { id = 'session', name = 'Session EXP / LP received', label = 'Earned', enabled = false, help = 'Adds up EXP or LP rewards received during this session, using whichever one the bar shows. EXP recovered from Raise does not count here.' },
    { id = 'net', name = 'Session progress', label = 'Net', enabled = false, help = 'Shows how much your EXP or LP has changed this session. EXP lost on death and recovered from Raise count here, along with other EXP changes. Points lost because you were capped do not count.' },
    { id = 'elapsed', name = 'Session time', label = 'Time', enabled = false, help = 'Shows how long this session has been running. Time while paused or while Momentum was unloaded does not count.' },
    { id = 'average', name = 'Average EXP / LP gain', label = 'Average', enabled = false, help = 'Shows the average EXP or LP reward for this session, using whichever one the bar shows.' },
    { id = 'best_chain', name = 'Best EXP chain', label = 'Best chain', enabled = false, help = 'Shows the highest EXP chain number recorded during this session.' },
    { id = 'dedication', name = 'Dedication status and timer', label = '', enabled = false, help = 'Shows whether Dedication is active and its time left when the game provides it. Choose this to track the buff.' },
    { id = 'status', name = 'Tracking status', label = '', enabled = false, help = 'Shows whether the session is tracking, paused, waiting to calculate a rate, or at the EXP or LP cap.' },
    { id = 'sync', name = 'Level Sync', label = 'Sync', enabled = false, help = 'Shows your normal level and synced level. Open Details to see the level difference or try a Level Sync penalty estimate.' },
    { id = 'no_exp', name = 'No EXP reason', label = '', enabled = false, help = 'Shows why you missed EXP when Phoenix provides a reason. A missing reward alone cannot tell Momentum what happened.' },
    { id = 'exp_progress', name = 'EXP progress', label = 'EXP', enabled = false, help = 'Shows your current EXP and the amount needed to fill your EXP bar, even while the main bar shows LP.' },
    { id = 'lp_progress', name = 'LP toward next merit point', label = 'LP', enabled = false, help = 'Shows your LP toward the next merit point, out of 10,000, even while the main bar shows EXP. When your merit points are full, spend at least one before earning another.' },
    { id = 'exp_rate', name = 'EXP/HR (always)', label = 'EXP/HR', enabled = false, help = 'Shows EXP per hour even while the main bar shows LP. Choose the time period and which EXP changes count in Tracking.' },
    { id = 'lp_rate', name = 'LP/HR (always)', label = 'LP/HR', enabled = false, help = 'Shows limit points per hour even while the main bar shows EXP. Choose the time period and which LP changes count in Tracking.' },
    { id = 'exp_session', name = 'Session EXP', label = 'EXP earned', enabled = false, help = 'Adds up the EXP rewards received during this session.' },
    { id = 'lp_session', name = 'Session LP', label = 'LP earned', enabled = false, help = 'Adds up the LP rewards received during this session.' },
    { id = 'average3', name = 'Average of last 3 gains', label = 'Avg3', enabled = false, help = 'Shows the average of your last three EXP or LP rewards, using whichever one the bar shows. With fewer than three rewards, it uses the ones available. Rewards are not a kill count.' },
    { id = 'average10', name = 'Average of last 10 gains', label = 'Avg10', enabled = false, help = 'Shows the average of your last ten EXP or LP rewards, using whichever one the bar shows. With fewer than ten rewards, it uses the ones available.' },
    { id = 'average_n', name = 'Average recent gains', label = 'Avg N', enabled = false, help = 'Shows the average of your recent EXP or LP rewards. Choose how many rewards to use in Tracking.' },
    { id = 'sample_count', name = 'Gains counted', label = 'Samples', enabled = false, help = 'Shows how many recent EXP or LP gains are available and how many you asked to use. If you asked for ten but have only six, the average uses those six.' },
    { id = 'minimum', name = 'Lowest recent gain', label = 'Low', enabled = false, help = 'Shows the smallest EXP or LP reward among the recent rewards you chose to count.' },
    { id = 'maximum', name = 'Highest recent gain', label = 'High', enabled = false, help = 'Shows the largest EXP or LP reward among the recent rewards you chose to count.' },
    { id = 'median', name = 'Middle recent gain', label = 'Median', enabled = false, help = 'Shows the middle value when recent EXP or LP gains are sorted from lowest to highest. With an even number of gains, it averages the two middle values.' },
    { id = 'food', name = 'Food effect', label = 'Food', enabled = false, help = 'Shows your food effect and its time left. The food name and timer only appear when Momentum knows them.' },
    { id = 'ring', name = 'EXP ring', label = 'Ring', enabled = false, help = 'Shows the charges and recast for an EXP ring you own when the game provides them. Momentum does not use the ring for you.' },
    { id = 'merits_session', name = 'Merit points earned this session', label = 'Merits earned', enabled = false, help = 'Counts whole merit points earned since this session started. Spending merit points does not lower this count. LP you already had can help earn the first merit point.' },
    { id = 'merit_headroom', name = 'Merit points before cap', label = 'Merit slots', enabled = false, help = 'Shows how many more merit points you can hold. For example, 3 out of 10 leaves room for 7. At zero, spend a merit point before earning another.' },
    { id = 'lp_remaining', name = 'LP to next merit point', label = 'LP needed', enabled = false, help = 'Shows the LP needed for your next merit point, even while the main bar shows EXP. Spend merits means you must spend a merit point before earning another.' },
    { id = 'merit_eta', name = 'Time to next merit point', label = 'Next merit', enabled = false, help = 'Estimates when you will earn your next merit point at your current LP/HR. -- means Momentum does not know your LP/HR or how many merit points you can hold yet. Spend merits means your merit points are full.' },
    { id = 'gil', name = 'Current gil', label = 'Gil', enabled = false, help = 'Shows the gil you are carrying. This keeps updating while the session is paused. -- means your current gil is not known yet.' },
    { id = 'gil_gained', name = 'Gil gained this session', label = 'Gained', enabled = false, help = 'Adds up increases in your gil while the session is running, including trades, deliveries, and sales. It does not estimate the value of items.' },
    { id = 'gil_spent', name = 'Gil spent this session', label = 'Spent', enabled = false, help = 'Adds up decreases in your gil while the session is running, including purchases, trades, deliveries, and fees.' },
    { id = 'gil_net', name = 'Gil change this session', label = 'Net gil', enabled = false, help = 'Shows gil gained minus gil spent during this session. A negative number means you spent more than you gained.' },
    { id = 'gil_rate', name = 'Gil/HR', label = 'Gil/HR', enabled = false, help = 'Shows gil gained minus gil spent per hour. It needs one minute of tracking after your first gil change. Paused time and time while your gil is unknown do not count.' },
    { id = 'dyna_zone', name = 'Dynamis zone', label = '', enabled = false, help = 'Shows the Dynamis zone for this run.' },
    { id = 'dyna_time', name = 'Dynamis time left', label = 'Time', enabled = false, help = 'Time left on your Perpetual Hourglass. Time extensions update it automatically. Resetting or pausing your EXP session does not stop it. -- means unknown; ~ means your computer clock is being used until server time is available.' },
    { id = 'dyna_extensions', name = 'Dynamis time extensions', label = 'TE', enabled = false, help = 'Shows the total minutes added to this run. Open Dynamis for the extensions seen so far. Joining late can recover the minutes from your hourglass without knowing which monsters were defeated.' },
    { id = 'dyna_currency', name = 'Dynamis currency found', label = 'Currency', enabled = false, help = 'Adds up currency seen in the treasure pool. A hundred-piece counts as 100. This is the run total seen by Momentum, not just what you received.' },
    { id = 'dyna_af2', name = 'Relic armor found', label = 'AF2', enabled = false, help = 'Counts relic armor drops seen in the treasure pool. Open Dynamis for item names and jobs.' },
    { id = 'dyna_currency_received', name = 'Dynamis currency received', label = 'Mine', enabled = false, help = 'Currency awarded to you during this run, counted in singles. Trading or moving currency between bags does not add to it.' },
    { id = 'dyna_currency_rate', name = 'Dynamis currency per hour', label = 'Currency/HR', enabled = false, help = 'Currency found per hour since tracking started or totals were cleared. Partial runs can include offline time and missing drops. Hundred-pieces count as 100.' },
    { id = 'dyna_af2_received', name = 'Relic armor received', label = 'My AF2', enabled = false, help = 'Counts relic armor awarded to you during this run.' },
    { id = 'dyna_bynes', name = 'Byne bills found', label = 'Bynes', enabled = false, help = 'Byne bills seen in the treasure pool, counted in singles. One 100 Byne Bill counts as 100.' },
    { id = 'dyna_bronze', name = 'Bronzepieces found', label = 'Bronze', enabled = false, help = 'San d\'Orian currency seen in the treasure pool, counted in singles. One M. Silverpiece counts as 100.' },
    { id = 'dyna_shells', name = 'Whiteshells found', label = 'Shells', enabled = false, help = 'Windurstian currency seen in the treasure pool, counted in singles. One L. Jadeshell counts as 100.' },
    { id = 'dyna_bynes_received', name = 'Byne bills received', label = 'My bynes', enabled = false, help = 'Byne bills awarded to you, counted in singles.' },
    { id = 'dyna_bronze_received', name = 'Bronzepieces received', label = 'My bronze', enabled = false, help = 'San d\'Orian currency awarded to you, counted in singles.' },
    { id = 'dyna_shells_received', name = 'Whiteshells received', label = 'My shells', enabled = false, help = 'Windurstian currency awarded to you, counted in singles.' },
    { id = 'dyna_kills', name = 'Dynamis monsters defeated', label = 'Defeated', enabled = false, help = 'Counts monster deaths seen by Momentum. Monsters outside your range may be missed. This is not the number left in the zone.' },
    { id = 'dyna_objectives', name = 'Dynamis objectives', label = 'Objectives', enabled = false, help = 'Shows confirmed objectives completed out of the listed objectives for this zone. Unseen objectives stay unknown. Open Dynamis for the full list.' },
    { id = 'dyna_pool', name = 'Dynamis treasure pool', label = 'Pool', enabled = false, help = 'Shows how many items are waiting in the treasure pool. Open Dynamis to see them.' },
    { id = 'dyna_subjob', name = 'Dynamis support job', label = 'Support job', enabled = false, help = 'Shows whether your support job is restricted. This follows your actual status effect.' },
    { id = 'dyna_weakness', name = 'Dynamis Weakness timer', label = 'Weakness', enabled = false, help = 'Shows your current Weakness timer. Re-entering an active Phoenix Dynamis run applies 10 minutes of Weakness.' },
    { id = 'dyna_next_entry', name = 'Next Dynamis entry', label = 'Next entry', enabled = false, help = 'Shows the observed 72-hour Phoenix account lockout. Account timers can include entries recorded on your grouped characters on this computer. Unobserved entries and other requirements cannot be checked.' },
    { id = 'zone_time', name = 'Time in zone', label = 'In zone', enabled = false, help = 'Counts time since you entered this zone. ~ means Momentum loaded during this visit and only knows the time observed. Session pause and reset do not stop it.' },
    { id = 'zone_name', name = 'Current zone', label = '', enabled = false, help = 'Shows the name of your current zone.' },
    { id = 'event_name', name = 'Assault or battlefield name', label = '', enabled = false, help = 'Shows the current Assault, Limbus route, BCNM, KSNM, or ENM. A manual layout does not start a run.' },
    { id = 'event_time', name = 'Assault or battlefield time left', label = 'Time', enabled = false, help = 'Shows the time left from normal game updates. ~ means the timer is estimated. -- means the time is unknown. Session pause and reset leave this running.' },
    { id = 'event_elapsed', name = 'Assault or battlefield time spent', label = 'Elapsed', enabled = false, help = 'Counts the part of this run Momentum has observed. Loading partway through a fight cannot recover unseen time.' },
    { id = 'event_objective', name = 'Assault or battlefield objective', label = '', enabled = false, help = 'Shows the current objective and progress seen by Momentum. Unseen enemies and hidden objectives are not counted as complete. Open Events for the full list.' },
    { id = 'event_status', name = 'Assault or battlefield status', label = '', enabled = false, help = 'Shows whether this run is fighting, ready to finish, won, lost, or only partly observed. Defeating a boss does not always mean the run is won.' },
    { id = 'event_kills', name = 'Assault or battlefield deaths seen', label = 'Defeated', enabled = false, help = 'Counts enemy deaths seen during this run. Repeated deaths and enemies out of range mean this is not a universal enemies remaining count.' },
    { id = 'event_points', name = 'Assault points earned', label = 'Points', enabled = false, help = 'Shows Assault points confirmed during this run. Last observed balances for each area are listed under Events.' },
    { id = 'event_exp', name = 'Battlefield EXP received', label = 'EXP', enabled = false, help = 'Adds EXP awards seen during this run. This is what you received, not the possible reward listed for the fight.' },
    { id = 'event_lp', name = 'Battlefield LP received', label = 'LP', enabled = false, help = 'Adds limit point awards seen during this run. This stays separate from the EXP session.' },
    { id = 'event_floor', name = 'Limbus floor', label = 'Floor', enabled = false, help = 'Shows the last floor identified from your position or an enemy death seen by Momentum. A single-floor route shows 1. It can lag behind after you move. -- means the floor is not known yet.' },
    { id = 'event_extensions', name = 'Limbus time extensions', label = 'TE', enabled = false, help = 'Shows the number of time extensions seen and minutes added during this run. Loading late can miss earlier extensions.' },
    { id = 'event_coins', name = 'Ancient Beastcoins found', label = 'Coins', enabled = false, help = 'Counts Ancient Beastcoins seen in the treasure pool during this Limbus run.' },
    { id = 'event_coins_received', name = 'Ancient Beastcoins received', label = 'My coins', enabled = false, help = 'Counts Ancient Beastcoins awarded to you during this Limbus run. Moving coins between bags does not add to this.' },
    { id = 'event_materials', name = 'Limbus upgrade materials found', label = 'Materials', enabled = false, help = 'Counts AF upgrade materials seen in the treasure pool. Open Events for item names and jobs.' },
    { id = 'event_materials_received', name = 'Limbus upgrade materials received', label = 'My materials', enabled = false, help = 'Counts AF upgrade materials awarded to you during this Limbus run.' },
    { id = 'event_drops', name = 'Assault or battlefield drops found', label = 'Drops', enabled = false, help = 'Counts items seen in the treasure pool during this run. Events keeps the item list separate from items awarded to you.' },
    { id = 'event_received', name = 'Assault or battlefield drops received', label = 'Mine', enabled = false, help = 'Counts items awarded to you during this run. Items found in the pool are tracked separately.' },
    { id = 'event_best', name = 'Personal best clear time', label = 'Best', enabled = false, help = 'Shows your fastest confirmed clear recorded for this fight. It is separate from the battlefield record reported by the game.' },
    { id = 'limbus_next_entry', name = 'Next Limbus entry', label = 'Limbus entry', enabled = false, help = 'Shows this character\'s observed Limbus entry cooldown. Phoenix starts the wait when Cosmo-Cleanse is consumed on entry. This is separate from your optional account reminder.' },
    { id = 'limbus_account_entry', name = 'Limbus account reminder', label = 'Account wait', enabled = false, help = 'Shows the latest Limbus entry recorded for your local account group. This is a shared reminder, not a server-enforced account lockout. Unobserved entries cannot be checked.' },
    { id = 'enm_next_entry', name = 'Next ENM key item', label = 'Next ENM', enabled = false, help = 'Shows the observed wait for the current ENM key-item group. Phoenix starts this cooldown when the key item is obtained. Fights sharing that key item share this wait. Events lists each known group.' },
    { id = 'assault_tags', name = 'Stored Imperial Army I.D. tags', label = 'Tags', enabled = false, help = 'Shows the last stored Imperial Army I.D. tag count sent by Rytaal. Your carried tag is listed separately under Events. The stored count is not guessed between visits.' },
    { id = 'assault_next_tag', name = 'Next Imperial Army I.D. tag', label = 'Next tag', enabled = false, help = 'Shows the next tag refill observed through Rytaal\'s normal menu. -- means Momentum has not seen a refill time.' },
    { id = 'beastmen_seals', name = 'Stored Beastmen\'s Seals', label = 'B. seals', enabled = false, help = 'Shows your last confirmed Beastmen\'s Seal balance with Shami. Seals in Inventory are counted separately. Talk to Shami, deposit seals, or buy an orb to refresh it. -- means no balance has been seen yet.' },
    { id = 'kindred_seals', name = 'Stored Kindred\'s Seals', label = 'K. seals', enabled = false, help = 'Shows your last confirmed Kindred\'s Seal balance with Shami. Seals in Inventory are counted separately. Talk to Shami, deposit seals, or buy an orb to refresh it. -- means no balance has been seen yet.' },
    { id = 'beastcoins_stored', name = 'Stored Ancient Beastcoins', label = 'Stored coins', enabled = false, help = 'Shows your last observed Ancient Beastcoin balance stored with Sagheera. This is separate from coins carried or found during a run.' },
    { id = 'beastcoins_carried', name = 'Ancient Beastcoins in Inventory', label = 'Carried coins', enabled = false, help = 'Counts Ancient Beastcoins in your Inventory bag. Other bags and stored coins are separate. -- means Inventory has not been read yet.' },
    { id = 'beastmen_carried', name = 'Beastmen\'s Seals in Inventory', label = 'Carried B. seals', enabled = false, help = 'Counts Beastmen\'s Seals in your Inventory bag only. Seals in other bags or stored with Shami are not included. -- means Inventory has not been read yet.' },
    { id = 'kindred_carried', name = 'Kindred\'s Seals in Inventory', label = 'Carried K. seals', enabled = false, help = 'Counts Kindred\'s Seals in your Inventory bag only. Seals in other bags or stored with Shami are not included. -- means Inventory has not been read yet.' },
    { id = 'inventory_slots', name = 'Inventory slots', label = 'Inventory', enabled = false, help = 'Shows used Inventory slots and total slots, such as 60 / 80. Each stack uses one slot. Counts stay live when you pause or reset your session. -- means Inventory is not known yet.' },
    { id = 'inventory_free', name = 'Inventory free slots', label = 'Inventory free', enabled = false, help = 'Shows empty slots in your Inventory. Each stack uses one slot. Counts stay live when you pause or reset your session. -- means Inventory is not known yet.' },
    { id = 'satchel_slots', name = 'Mog Satchel slots', label = 'Satchel', enabled = false, help = 'Shows used Mog Satchel slots and total slots, such as 35 / 80. Each stack uses one slot. Counts stay live when you pause or reset your session. -- means your Mog Satchel is not known yet.' },
    { id = 'satchel_free', name = 'Mog Satchel free slots', label = 'Satchel free', enabled = false, help = 'Shows empty slots in your Mog Satchel. Each stack uses one slot. Counts stay live when you pause or reset your session. -- means your Mog Satchel is not known yet.' },
    { id = 'farm_items', name = 'Items received this session', label = 'Items', enabled = false, help = 'Counts individual treasure items awarded to you this session. Other players\' items, purchases, trades, and bag moves do not count. Pause stops this total; Reset session clears it.' },
    { id = 'farm_rate', name = 'Items/HR', label = 'Items/HR', enabled = false, help = 'Shows treasure items received per hour. It starts with your first received item and needs one minute of tracking. Paused, offline, and unavailable time do not count.' },
    { id = 'farm_time', name = 'Farming time', label = 'Farm time', enabled = false, help = 'Shows the tracked time since your first received treasure item. It does not need EXP. Paused, offline, and unavailable time do not count.' },
    { id = 'farm_last', name = 'Time since last item', label = 'Last item', enabled = false, help = 'Shows farming time since your last received treasure item. -- means none has been received this session.' },
    { id = 'farm_watched', name = 'Watched item received', label = 'Watched', enabled = false, help = 'Shows the item selected in Farming and how many you received this session. Choose a goal to track items or stacks.' },
    { id = 'farm_watched_rate', name = 'Watched item per hour', label = 'Watched/HR', enabled = false, help = 'Shows the selected item\'s received quantity per hour over your farming time. It needs one minute of tracking after the first received treasure item.' },
    { id = 'farm_watched_last', name = 'Time since watched item', label = 'Last watched', enabled = false, help = 'Shows farming time since you last received the item selected in Farming. -- means none has been received this session. Paused and offline time do not count.' },
    { id = 'farm_goal', name = 'Farming item goal', label = 'Item goal', enabled = false, help = 'Shows progress toward the selected item goal in Farming. A stack goal uses that item\'s stack size. Only treasure awarded to you counts.' },
    { id = 'farm_pool', name = 'Treasure pool drops seen', label = 'Pool found', enabled = false, help = 'Counts new treasure items your client saw enter the pool this session, including items awarded to other players. Existing items seen on loading do not count as new drops.' },
    { id = 'farm_mob_gil', name = 'Gil from mobs', label = 'Mob gil', enabled = false, help = 'Adds up gil awarded to you by defeated monsters while this session is running. This is separate from all changes in your carried gil.' },
    { id = 'farm_value', name = 'Estimated loot value', label = 'Loot value', enabled = false, help = 'Estimates the value of received items using the unit prices you enter in Farming. Unpriced items are not valued. This is separate from actual gil and is not added to profit.' },
    { id = 'farm_value_rate', name = 'Estimated loot value per hour', label = 'Value/HR', enabled = false, help = 'Estimates received item value per hour using your manual unit prices and farming time. It needs one minute of tracking. This is not actual gil earned.' },
};

defaults.ALERTS = {
    { 'level', 'Level gained' }, { 'merit', 'Merit point gained' }, { 'goal', 'Goal reached' }, { 'cap', 'Merit points almost full' },
    { 'food_soon', 'Food effect ending soon' }, { 'dedication_end', 'Dedication wore off' },
    { 'ring_ready', 'EXP ring ready' }, { 'no_exp', 'No EXP reason' }, { 'chain_soon', 'EXP chain timer low' },
    { 'dyna_time', 'Dynamis time running low' }, { 'dyna_extension', 'Dynamis time extended' },
    { 'dyna_wanted', 'Wanted Dynamis drop' }, { 'dyna_pool', 'Treasure pool item expiring' },
    { 'dyna_clear', 'Dynamis clear obtained' }, { 'dyna_subjob', 'Support job unlocked' },
    { 'event_time', 'Assault or battlefield time running low' }, { 'event_extension', 'Limbus time extended' },
    { 'event_objective', 'Assault or battlefield objective completed' }, { 'event_clear', 'Assault or battlefield won' },
    { 'event_failure', 'Assault or battlefield lost' }, { 'event_drop', 'Wanted Assault or battlefield drop' },
    { 'event_ready', 'Observed entry cooldown ended' },
    { 'farm_item', 'Wanted item received' }, { 'farm_goal', 'Farming item goal reached' }, { 'farm_space', 'Bag space running low' },
};

defaults.STARTER_LAYOUTS = {
    Minimal = { 'progress', 'remaining', 'rate' },
    Leveling = { 'job', 'progress', 'remaining', 'rate', 'chain' },
    Merits = { 'lp_rate', 'merits', 'lp_remaining', 'merit_eta' },
    Dynamis = { 'dyna_zone', 'dyna_time', 'dyna_extensions', 'dyna_currency', 'dyna_af2' },
    Assault = { 'event_name', 'event_time', 'event_objective', 'event_status' },
    Limbus = { 'event_name', 'event_time', 'event_floor', 'event_coins' },
    BCNM = { 'event_name', 'event_time', 'event_objective', 'event_status' },
    KSNM = { 'event_name', 'event_time', 'event_objective', 'event_status' },
    ENM = { 'event_name', 'event_time', 'event_objective', 'event_status' },
    Farming = { 'farm_items', 'farm_rate', 'gil_net', 'gil_rate', 'inventory_free' },
};

function defaults.apply_starter(settings, name)
    local starter = defaults.STARTER_LAYOUTS[name];
    if not starter then return false; end
    local chosen, ordered = {}, {};
    for _, id in ipairs(starter) do chosen[id] = true; ordered[#ordered + 1] = id; end
    for _, item in ipairs(defaults.READOUTS) do
        settings.display.enabled[item.id] = chosen[item.id] == true;
        if not chosen[item.id] then ordered[#ordered + 1] = item.id; end
    end
    settings.display.order, settings.display.preset = ordered, name;
    return true;
end

local function copy(value)
    if type(value) ~= 'table' then return value; end
    local result = {};
    for key, entry in pairs(value) do result[key] = copy(entry); end
    return result;
end

defaults.copy = copy;

function defaults.make()
    local settings = {
        appearance_version = 0,
        bar = { docked = true, anchor = 'bottom', chat_alignment = 'left', start = 0, auto_width = true, hide_typing = true,
            x = 0, y = 500, width = 640, height = 18, bottom = 2, locked = false, snap = true },
        display = { mode = 'auto', alignment = 'left', label_position = 'before', order = {}, enabled = {}, labels = {}, dividers = {}, colors = {}, divider = ' ', label_divider = ' ',
            groups_enabled = false, groups = {}, priority_overflow = false, priorities = {}, pinned = {}, conditions = {},
            chain_strip = true, short = false, spacing = 8, preset = 'Leveling', auto_layout = false, hover = true, show_fill = true, show_text = true, show_subjob = false },
        tracking = { window = 900, rate_basis = 'earned', goal_merits = 5, hide_idle = false, average_count = 10,
            goal_type = 'stored_merits', goal_level = 75, goal_exp = 10000, goal_session_merits = 1, goal_buffer = 10000 },
        sessions = { resume = true, retention = 30 },
        modes = { selected = 'auto', active = 'exp', layout_version = 0, auto = {}, exp = {}, merits = {}, farming = {}, farming_previous = 'exp', previous_display = {} },
        farming = { selected_item = 0, wanted = {}, goal = 0, goal_unit = 'items', stack_size = 1, prices = {},
            goal_fill = false, auto_layout = false, low_slots = 5, space_bag = 'inventory' },
        dynamis = { enabled = true, auto_layout = true, layout_active = false, wanted_jobs = {}, wanted_items = {}, retention = 30,
            warning_minutes = { 10, 5, 1 }, pool_warning_seconds = 60 },
        events = { enabled = true, auto_layout = true, history_limit = 30, wanted = {}, warning_minutes = 5, enm_group = 0, layouts = {} },
        account = { group = '', share_dynamis = true, share_limbus = true },
        planner = { level = 50, population = 0 },
        alerts = { food_enabled = false, food_sound = 'FF VII Save.mp3', food_volume = 100, events = {},
            food_soon_seconds = 60, chain_soon_seconds = 10, cap_headroom = 1,
            quiet_paused = true, quiet_events = true },
        style = { preset = 'Phoenix', palette_version = 0, font = 'Segoe UI', window_font = 'Match bar', font_size = 13,
            sharp_client_text = true, opacity = 0.96, rounding = 5, fill_style = 'rail',
            fill_direction = 'right', border = false, text_shadow = false,
            colors = theme.colors('Phoenix'), window_colors = theme.window_colors('Phoenix') },
        visibility = { mode = 'keep', chat_log = false, map = true, event = true, game_ui = true },
        window = { open = false, width = 920, height = 660, x = 80, y = 60, tab = 'Display', font_size = 18,
            sections = {}, compact_navigation = false },
        preview = { show = false, scenario = 'Leveling' }, shared = false, job_links = {},
    };
    for _, alert in ipairs(defaults.ALERTS) do
        settings.alerts.events[alert[1]] = { visual = false, sound = false, file = '', volume = 100, cooldown = 30 };
    end
    for _, item in ipairs(defaults.READOUTS) do
        settings.display.order[#settings.display.order + 1] = item.id;
        settings.display.enabled[item.id] = item.enabled;
        settings.display.labels[item.id] = item.label;
        settings.display.dividers[item.id] = true;
        settings.display.groups[item.id] = 'left';
        settings.display.priorities[item.id] = 50;
        settings.display.pinned[item.id] = false;
        settings.display.conditions[item.id] = 'always';
    end
    settings.dynamis.layout = copy(settings.display);
    defaults.apply_starter({ display = settings.dynamis.layout }, 'Dynamis');
    settings.dynamis.layout.divider = ' | ';
    for kind, name in pairs(require('ui.event_layout').names) do
        local display = copy(settings.display);
        defaults.apply_starter({ display = display }, name);
        display.divider = ' | ';
        settings.events.layouts[kind] = display;
    end
    return settings;
end

local function merge(target, source)
    for key, value in pairs(source) do
        if type(target[key]) ~= type(value) then
            target[key] = copy(value);
        elseif type(value) == 'table' then
            merge(target[key], value);
        end
    end
end

local function number(value, low, high, fallback)
    value = tonumber(value);
    if not value or value ~= value or value == math.huge or value == -math.huge then return fallback; end
    return math.max(low, math.min(high, value));
end

local function plain(value, limit)
    return tostring(value):gsub('[^ -~]', ''):sub(1, limit);
end

local function sound_file(value)
    value = value:match('[^\\/:]*$'):gsub('[%c"]', '');
    if #value > 200 or value:find('^%.*$') then return ''; end
    return value;
end

local function choice(value, choices, fallback)
    for _, valid in ipairs(choices) do if value == valid then return value; end end
    return fallback;
end

local readout_options = { 'enabled', 'labels', 'dividers', 'colors', 'groups', 'priorities', 'pinned', 'conditions' };
local function retire_bonus_readout(display)
    if type(display) ~= 'table' then return; end
    local retired = false;
    for _, key in ipairs(readout_options) do
        if type(display[key]) == 'table' and display[key].dedication_budget ~= nil then retired = true; break; end
    end
    if not retired and type(display.order) == 'table' then
        for _, id in ipairs(display.order) do if id == 'dedication_budget' then retired = true; break; end end
    end
    if not retired then return; end
    local enabled = type(display.enabled) == 'table' and display.enabled or {};
    local replace = enabled.dedication_budget == true and enabled.dedication ~= true;
    if replace then
        enabled.dedication = true;
        if type(display.labels) == 'table' then display.labels.dedication = ''; end
    end
    if type(display.order) == 'table' then
        local order = {};
        for _, id in ipairs(display.order) do
            if id == 'dedication_budget' then
                if replace then order[#order + 1] = 'dedication'; end
            elseif id ~= 'dedication' or not replace then order[#order + 1] = id; end
        end
        display.order = order;
    end
    for _, key in ipairs(readout_options) do
        local values = display[key];
        if type(values) == 'table' then
            if replace and key ~= 'enabled' and key ~= 'labels' and values.dedication_budget ~= nil then
                values.dedication = copy(values.dedication_budget);
            end
            values.dedication_budget = nil;
        end
    end
end

local function tidy_saved_display(display, fresh, known)
    local order = type(display.order) == 'table' and copy(display.order) or {};
    merge(display, fresh);
    display.order = {};
    local seen = {};
    for _, id in ipairs(order) do
        if known[id] and not seen[id] then display.order[#display.order + 1] = id; seen[id] = true; end
    end
    for _, item in ipairs(defaults.READOUTS) do
        local id = item.id;
        if not seen[id] then display.order[#display.order + 1] = id; end
        display.labels[id] = plain(display.labels[id], 32);
        display.groups[id] = choice(display.groups[id], { 'left', 'center', 'right' }, 'left');
        display.priorities[id] = math.floor(number(display.priorities[id], 0, 100, 50));
        display.conditions[id] = choice(display.conditions[id], { 'always', 'known', 'exp', 'lp', 'synced', 'chain', 'dedication', 'food' }, 'always');
    end
    display.spacing = number(display.spacing, 0, 24, 8);
    display.divider, display.label_divider = plain(display.divider, 16), plain(display.label_divider, 8);
    display.mode = choice(display.mode, { 'auto', 'exp', 'lp' }, 'auto');
    display.alignment = choice(display.alignment, { 'left', 'center', 'right' }, 'left');
    display.label_position = choice(display.label_position, { 'before', 'after' }, 'before');
    for id, color in pairs(display.colors) do
        if not known[id] or type(color) ~= 'table' then display.colors[id] = nil;
        else for i = 1, 4 do color[i] = number(color[i], 0, 1, 1); end end
    end
end

function defaults.tidy(settings)
    if type(settings) ~= 'table' then return defaults.make(); end
    retire_bonus_readout(settings.display);
    if type(settings.modes) == 'table' then
        for _, key in ipairs({ 'exp', 'merits', 'farming', 'previous_display', 'legacy_auto_display' }) do retire_bonus_readout(settings.modes[key]); end
    end
    if type(settings.dynamis) == 'table' then
        retire_bonus_readout(settings.dynamis.layout);
        retire_bonus_readout(settings.dynamis.previous_display);
    end
    local visibility = type(settings.visibility) == 'table' and settings.visibility.mode or nil;
    local fresh = defaults.make();
    local order = type(settings.display) == 'table' and settings.display.order or nil;
    local saved_order = type(order) == 'table' and copy(order) or {};
    local dynamis = type(settings.dynamis) == 'table' and settings.dynamis or {};
    local dyna_order = type(dynamis.layout) == 'table' and dynamis.layout.order or nil;
    dyna_order = type(dyna_order) == 'table' and copy(dyna_order) or copy(fresh.dynamis.layout.order);
    local warnings = type(dynamis.warning_minutes) == 'table' and copy(dynamis.warning_minutes) or copy(fresh.dynamis.warning_minutes);
    merge(settings, fresh);
    settings.alerts.events.dedication_low, settings.alerts.events.sync_change, settings.alerts.dedication_low_points = nil, nil, nil;
    local old_section = 'Alerts/Level Sync and missed EXP';
    if settings.window.sections['Alerts/Missed EXP'] == nil then settings.window.sections['Alerts/Missed EXP'] = settings.window.sections[old_section]; end
    settings.window.sections[old_section] = nil;
    local known, seen = {}, {};
    for _, item in ipairs(defaults.READOUTS) do known[item.id] = true; end
    settings.modes.selected = choice(settings.modes.selected, { 'auto', 'exp', 'merits', 'farming', 'dynamis', 'assault', 'limbus', 'bcnm', 'ksnm', 'enm' }, 'auto');
    settings.modes.active = choice(settings.modes.active, { 'exp', 'merits', 'farming' }, 'exp');
    settings.modes.farming_previous = choice(settings.modes.farming_previous, { 'exp', 'merits' }, 'exp');
    settings.modes.layout_version = settings.modes.layout_version == 1 and 1 or 0;
    settings.modes.auto.mode = choice(settings.modes.auto.mode, { 'auto', 'exp', 'lp' }, 'auto');
    settings.modes.auto.auto_layout = settings.modes.auto.auto_layout == true;
    for _, key in ipairs({ 'exp', 'merits', 'farming', 'previous_display' }) do
        if next(settings.modes[key]) then tidy_saved_display(settings.modes[key], fresh.display, known); end
    end
    if type(settings.modes.legacy_auto_display) == 'table' then tidy_saved_display(settings.modes.legacy_auto_display, fresh.display, known); end
    if type(settings.dynamis.previous_display) == 'table' then tidy_saved_display(settings.dynamis.previous_display, fresh.display, known); end
    for kind in pairs(require('ui.event_layout').names) do tidy_saved_display(settings.events.layouts[kind], fresh.events.layouts[kind], known); end
    if type(settings.events.previous_display) == 'table' then tidy_saved_display(settings.events.previous_display, fresh.display, known); end
    settings.events.active_kind = choice(settings.events.active_kind, { 'assault', 'limbus', 'bcnm', 'ksnm', 'enm' }, nil);
    settings.events.history_limit = math.floor(number(settings.events.history_limit, 1, 100, 30));
    settings.events.warning_minutes = math.floor(number(settings.events.warning_minutes, 1, 30, 5));
    settings.events.enm_group = math.floor(number(settings.events.enm_group, 0, 100, 0));
    local wanted = {};
    for id, enabled in pairs(settings.events.wanted) do
        local item = tonumber(id);
        if enabled == true and item and item % 1 == 0 and item > 0 and item <= 65535 then wanted[tostring(item)] = true; end
    end
    settings.events.wanted = wanted;
    local farming = settings.farming;
    farming.selected_item = math.floor(number(farming.selected_item, 0, 65535, 0));
    farming.goal = math.floor(number(farming.goal, 0, 1000000000, 0));
    farming.goal_unit = choice(farming.goal_unit, { 'items', 'stacks' }, 'items');
    farming.stack_size = math.floor(number(farming.stack_size, 1, 999, 1));
    farming.goal_fill, farming.auto_layout = farming.goal_fill == true, farming.auto_layout == true;
    farming.low_slots = math.floor(number(farming.low_slots, 0, 80, 5));
    farming.space_bag = choice(farming.space_bag, { 'inventory', 'satchel', 'both' }, 'inventory');
    local wanted_items, prices, wanted_count, price_count = {}, {}, 0, 0;
    for id, enabled in pairs(farming.wanted) do
        local item = tonumber(id);
        if wanted_count < 1024 and enabled == true and item and item % 1 == 0 and item > 0 and item <= 65535 then
            wanted_items[tostring(item)], wanted_count = true, wanted_count + 1;
        end
    end
    for id, price in pairs(farming.prices) do
        local item, amount = tonumber(id), tonumber(price);
        if price_count < 1024 and item and item % 1 == 0 and item > 0 and item <= 65535
            and amount and amount == amount and amount >= 0 and amount <= 999999999 then
            prices[tostring(item)], price_count = math.floor(amount), price_count + 1;
        end
    end
    farming.wanted, farming.prices = wanted_items, prices;
    settings.account.group = plain(settings.account.group, 80):match('^%s*(.-)%s*$');
    settings.display.order = {};
    for _, id in ipairs(saved_order) do
        if known[id] and not seen[id] then
            settings.display.order[#settings.display.order + 1] = id;
            seen[id] = true;
        end
    end
    for _, item in ipairs(defaults.READOUTS) do
        if not seen[item.id] then settings.display.order[#settings.display.order + 1] = item.id; end
        settings.display.labels[item.id] = plain(settings.display.labels[item.id], 32);
        settings.display.groups[item.id] = choice(settings.display.groups[item.id], { 'left', 'center', 'right' }, 'left');
        settings.display.priorities[item.id] = math.floor(number(settings.display.priorities[item.id], 0, 100, 50));
        settings.display.conditions[item.id] = choice(settings.display.conditions[item.id],
            { 'always', 'known', 'exp', 'lp', 'synced', 'chain', 'dedication', 'food' }, 'always');
    end
    local bar = settings.bar;
    bar.x = number(bar.x, -100000, 100000, fresh.bar.x);
    bar.y = number(bar.y, -100000, 100000, fresh.bar.y);
    bar.width = number(bar.width, 120, 16384, fresh.bar.width);
    bar.height = number(bar.height, 12, 120, fresh.bar.height);
    bar.bottom = number(bar.bottom, 2, 2000, fresh.bar.bottom);
    bar.anchor = choice(bar.anchor, { 'bottom', 'top' }, 'bottom');
    bar.chat_alignment = choice(bar.chat_alignment, { 'left', 'center' }, 'left');
    bar.start = math.floor(number(bar.start, 0, 16384, 0));
    if visibility == 'placement' then visibility = bar.docked and 'chat' or 'keep'; end
    settings.visibility.mode = choice(visibility, { 'chat', 'keep', 'always' }, fresh.visibility.mode);
    settings.display.spacing = number(settings.display.spacing, 0, 24, 8);
    settings.display.divider = plain(settings.display.divider, 16);
    settings.display.label_divider = plain(settings.display.label_divider, 8);
    settings.display.mode = choice(settings.display.mode, { 'auto', 'exp', 'lp' }, 'auto');
    if not settings.dynamis.layout_active and not settings.events.active_kind then
        if settings.modes.selected == 'exp' then settings.display.mode = 'exp';
        elseif settings.modes.selected == 'merits' then settings.display.mode = 'lp'; end
    end
    settings.display.alignment = choice(settings.display.alignment, { 'left', 'center', 'right' }, 'left');
    settings.display.label_position = choice(settings.display.label_position, { 'before', 'after' }, 'before');
    settings.style.font = plain(settings.style.font, 64);
    settings.style.window_font = plain(settings.style.window_font, 64);
    if settings.style.window_font == '' then settings.style.window_font = fresh.style.window_font; end
    settings.style.font_size = number(settings.style.font_size, 8, 48, 13);
    settings.style.sharp_client_text = settings.style.sharp_client_text ~= false;
    settings.style.opacity = number(settings.style.opacity, 0.05, 1, 0.96);
    settings.style.rounding = number(settings.style.rounding, 0, 24, 5);
    settings.style.fill_style = choice(settings.style.fill_style, { 'rail', 'full' }, 'rail');
    settings.style.fill_direction = choice(settings.style.fill_direction, { 'right', 'left' }, 'right');
    settings.tracking.window = number(settings.tracking.window, 0, 3600, 900);
    settings.tracking.rate_basis = choice(settings.tracking.rate_basis, { 'earned', 'net' }, 'earned');
    settings.tracking.goal_merits = math.floor(number(settings.tracking.goal_merits, 1, 999, 5));
    settings.tracking.average_count = math.floor(number(settings.tracking.average_count, 1, 100, 10));
    settings.tracking.goal_type = choice(settings.tracking.goal_type, { 'stored_merits', 'level', 'session_exp', 'session_merits', 'buffer' }, 'stored_merits');
    settings.tracking.goal_level = math.floor(number(settings.tracking.goal_level, 1, 75, 75));
    settings.tracking.goal_exp = math.floor(number(settings.tracking.goal_exp, 1, 10000000, 10000));
    settings.tracking.goal_session_merits = math.floor(number(settings.tracking.goal_session_merits, 1, 999, 1));
    settings.tracking.goal_buffer = math.floor(number(settings.tracking.goal_buffer, 1, 100000, 10000));
    settings.sessions.retention = math.floor(number(settings.sessions.retention, 1, 100, 30));
    settings.dynamis.retention = math.floor(number(settings.dynamis.retention, 1, 100, 30));
    if type(settings.dynamis.previous_display) ~= 'table' then settings.dynamis.previous_display = nil; end
    settings.dynamis.pool_warning_seconds = math.floor(number(settings.dynamis.pool_warning_seconds, 10, 240, 60));
    settings.dynamis.warning_minutes = {};
    local warning_seen = {};
    for _, minutes in ipairs(warnings) do
        if (minutes == 10 or minutes == 5 or minutes == 1) and not warning_seen[minutes] then
            settings.dynamis.warning_minutes[#settings.dynamis.warning_minutes + 1] = minutes;
            warning_seen[minutes] = true;
        end
    end
    table.sort(settings.dynamis.warning_minutes, function(left, right) return left > right; end);
    local jobs = { WAR = true, MNK = true, WHM = true, BLM = true, RDM = true, THF = true, PLD = true, DRK = true, BST = true,
        BRD = true, RNG = true, SAM = true, NIN = true, DRG = true, SMN = true, BLU = true, COR = true, PUP = true };
    for job, enabled in pairs(settings.dynamis.wanted_jobs) do
        if not jobs[job] or enabled ~= true then settings.dynamis.wanted_jobs[job] = nil; end
    end
    local items = {};
    for id, enabled in pairs(settings.dynamis.wanted_items) do
        local item = tonumber(id);
        if enabled == true and item and item % 1 == 0 and item > 0 and item <= 65535 then items[tostring(item)] = true; end
    end
    settings.dynamis.wanted_items = items;
    local dyna = settings.dynamis.layout;
    local dyna_seen = {};
    dyna.order = {};
    for _, id in ipairs(dyna_order) do
        if known[id] and not dyna_seen[id] then dyna.order[#dyna.order + 1] = id; dyna_seen[id] = true; end
    end
    for _, item in ipairs(defaults.READOUTS) do
        local id = item.id;
        if not dyna_seen[id] then dyna.order[#dyna.order + 1] = id; end
        dyna.labels[id] = plain(dyna.labels[id], 32);
        dyna.groups[id] = choice(dyna.groups[id], { 'left', 'center', 'right' }, 'left');
        dyna.priorities[id] = math.floor(number(dyna.priorities[id], 0, 100, 50));
        dyna.conditions[id] = choice(dyna.conditions[id], { 'always', 'known', 'exp', 'lp', 'synced', 'chain', 'dedication', 'food' }, 'always');
    end
    dyna.spacing = number(dyna.spacing, 0, 24, 8);
    dyna.divider, dyna.label_divider = plain(dyna.divider, 16), plain(dyna.label_divider, 8);
    dyna.mode = choice(dyna.mode, { 'auto', 'exp', 'lp' }, 'auto');
    dyna.alignment = choice(dyna.alignment, { 'left', 'center', 'right' }, 'left');
    dyna.label_position = choice(dyna.label_position, { 'before', 'after' }, 'before');
    settings.planner.level = math.floor(number(settings.planner.level, 10, 75, 50));
    settings.planner.population = math.floor(number(settings.planner.population, 0, 100000, 0));
    settings.alerts.food_volume = math.floor(number(settings.alerts.food_volume, 0, 100, 100) + 0.5);
    settings.alerts.food_sound = sound_file(settings.alerts.food_sound);
    for _, alert in ipairs(defaults.ALERTS) do
        local event = settings.alerts.events[alert[1]];
        event.volume = math.floor(number(event.volume, 0, 100, 100));
        event.cooldown = math.floor(number(event.cooldown, 0, 3600, 30));
        event.file = sound_file(event.file);
    end
    settings.alerts.food_soon_seconds = math.floor(number(settings.alerts.food_soon_seconds, 5, 600, 60));
    settings.alerts.chain_soon_seconds = math.floor(number(settings.alerts.chain_soon_seconds, 1, 60, 10));
    settings.alerts.cap_headroom = math.floor(number(settings.alerts.cap_headroom, 0, 30, 1));
    settings.window.width = number(settings.window.width, 320, 16384, 920);
    settings.window.height = number(settings.window.height, 240, 16384, 660);
    settings.window.x = number(settings.window.x, -100000, 100000, 80);
    settings.window.y = number(settings.window.y, -100000, 100000, 60);
    settings.window.font_size = number(settings.window.font_size, 12, 28, 18);
    settings.window.tab = choice(settings.window.tab, { 'Display', 'Tracking', 'Farming', 'Dynamis', 'Events', 'Details', 'Alerts', 'Appearance', 'Preview', 'Session', 'Profiles' }, 'Display');
    settings.preview.scenario = choice(settings.preview.scenario, { 'Leveling', 'Merits', 'Farming', 'Dynamis', 'Assault', 'Limbus', 'BCNM', 'KSNM', 'ENM', 'Capped', 'No data', 'Paused' }, 'Leveling');
    for key, color in pairs(settings.style.colors) do
        if fresh.style.colors[key] then
            for i = 1, 4 do color[i] = number(color[i], 0, 1, fresh.style.colors[key][i]); end
        end
    end
    for key, color in pairs(settings.style.window_colors) do
        if fresh.style.window_colors[key] then
            for i = 1, 4 do color[i] = number(color[i], 0, 1, fresh.style.window_colors[key][i]); end
        end
    end
    for _, display in ipairs({ settings.display, settings.dynamis.layout }) do
        for id, color in pairs(display.colors) do
            if not known[id] or type(color) ~= 'table' then display.colors[id] = nil;
            else for i = 1, 4 do color[i] = number(color[i], 0, 1, 1); end end
        end
    end
    require('ui.modes').prepare(settings);
    return settings;
end

return defaults;
