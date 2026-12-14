# Hatch a Lawyer & Get Rich! — Claude's guide

Roblox idle/gacha law-firm tycoon for a young audience.
**Start of every session:** `git pull` on `main`, then read [SESSION_LOG.md](SESSION_LOG.md) (current state, **In progress**,
open items), then this file.
**End of every session:** add a dated entry to SESSION_LOG.md, update anything here that changed, re-export the Studio
snapshot if you touched Studio (below), then commit and push. Small commits; `git pull --rebase` before pushing.
**Local sessions also push their changes into Studio before ending** (crnuch's rule, 2026-10-11): every script, model
and Config change goes into the place, not just git — 3-way merged (see "Pushing `src/` → Studio"); say what was
pushed and what wasn't.

## One team, one brain (2026-10-12)
Two people drive Claude on the same game, and **every Claude session works as one entity whose shared memory is this
repo** — local Claude memory is per machine, so anything the other side should know goes in here, not just in chat.
| Person | GitHub | Roblox | Machine |
| --- | --- | --- | --- |
| **crnuch** | `crunccy` (repo owner) | — | Mac: local Claude Code (Studio MCP + Blender) and cloud sessions |
| **mr.robe** | `ss-rob` | `mr_blox174` | Windows PC: local Claude Code (Studio MCP), repo at `Documents\HatchLawyers` |
- Sign every SESSION_LOG entry with who drove it: `## <date> — <crnuch|mr.robe>, <local|cloud> session: <topic>`.
- **Claim big work before starting it** under SESSION_LOG → **In progress** (who, what, since when) and push the claim,
  so two Claudes never rebuild the same thing (it happened with the egg zones: two different designs on 2026-10-12).
  Remove the claim when done. Both edit the same live Team Create place.
- Decisions either user makes are binding for both sides: write them into this file or the log as "user's call".

### Studio ↔ repo (studio/ snapshot + src/)
- **`studio/` = read-only snapshot of every script in the live place**, by Studio path (`studio/MANIFEST.json` lists
  Studio path, class, Enabled). Refresh it after any Studio edit: run `tools/studio_sync/receive_snapshot.ps1` (Windows) or
  `python3 tools/studio_sync/receive_snapshot.py --fresh` (Mac/Linux; `--port` if 8767 is taken), then `tools/studio_sync/ExportSnapshot.lua` in Studio
  (Edit mode). Never hand-edit `studio/`; it is what's live. **mr.robe's PC (repo in OneDrive):** OneDrive can lock
  files mid-sync, so the receiver fails some writes ("user-mapped section open"; 21 of 130 on 2026-10-20) and the
  snapshot silently keeps old copies - receive into a folder outside OneDrive, then copy into `studio/`, and check
  `src/` == `studio/` for what you pushed.
  **If the Studio MCP refuses HTTP to localhost** ("not in the Assistant HTTP allowlist", 2026-12-14): copy `src/` into
  `studio/` and compare each Source with an Adler-32 checksum from `execute_luau` (same sum in Python) instead.
- **`src/` = working copies**: scripts with changes not in Studio yet (cloud sessions write here), plus older mirrors.
  A `src/` file identical to its `studio/` twin is in sync.
- **Pushing `src/` → Studio:** re-export the snapshot first; if the Studio script changed since your `src/` work
  started, 3-way merge (base = the last commit where `src/` matched Studio; `git merge-file`) — never paste over it.
- **Editing Studio directly (local sessions):** re-export the snapshot and copy the new version over any `src/` twin
  that has no pending work; merge into `src/` files that do.

## Where things live
| What | Where |
| --- | --- |
| The game | Roblox Studio, Team Create — place "Hatch a Lawyer & Get Rich!", **placeId 94345095795403** |
| Rules, layout, gotchas | this file |
| Current state, open items, history | [SESSION_LOG.md](SESSION_LOG.md) |
| Economy numbers + how to retune | [docs/ECONOMY.md](docs/ECONOMY.md), sim: [tools/economy_sim.py](tools/economy_sim.py) (tests: `python3 -m unittest discover tools`) |
| Economy analysis, what needs attention | [docs/ECONOMY_REVIEW.md](docs/ECONOMY_REVIEW.md) |
| Original design manifesto | [docs/DESIGN.md](docs/DESIGN.md) — read its "Status" table; parts are superseded |
| Client roster + bios | [docs/CLIENTS.md](docs/CLIENTS.md) |
| Blender model remake plan | [docs/BLENDER_BRIEF.md](docs/BLENDER_BRIEF.md) |
| Zones map: reference breakdown + rules (lane of zones, walls, decoration, scattered eggs) | [docs/ZONES_REFERENCE.md](docs/ZONES_REFERENCE.md), shots in `references/zones-ref-*.webp` |
| Overhaul model exports (.fbx + looks per mesh, import steps) | [tools/zones/overhaul/README.md](tools/zones/overhaul/README.md), made by `tools/blender/overhaul/export_models.py` |
| World redesign (floating islands, Blender only until approved): audit, hub blockout, stages | [environment-redesign/README.md](environment-redesign/README.md) |
| Zone bosses ("Opposing Counsel"): six concepts + the egg-drop rule | [docs/BOSSES.md](docs/BOSSES.md) |
| Boss attack animation overhaul + crowd attacks (Megalodon first) | [docs/BOSS_ANIMATION.md](docs/BOSS_ANIMATION.md) |
| World ambience (per-zone fog, lighting, grading, ambient particles; client-only) | [docs/AMBIENCE.md](docs/AMBIENCE.md), shots in `art/ambience/` |
| Eggs v5: Blender eggs, hatch, incubator (pipeline, upload, install) | [docs/EGGS_V5.md](docs/EGGS_V5.md) |
| UI overhaul (2026-10-18): reference analysis, audit of every UI surface, icon ids, plan | [docs/UI_OVERHAUL.md](docs/UI_OVERHAUL.md); Figma design system: figma.com/design/PtgoaIbriizMlKEDFVxc8Q (Starter plan: Figma MCP = 20 calls/month) |
| **UI v3 (2026-10-23, crnuch's reference video): THE current UI look** - fonts, stripes, motion, purple windows | [docs/UI_STYLE_V3.md](docs/UI_STYLE_V3.md), stills in `references/ui-v3/` |
| Character style (lawyers, clients, Judge) — brick style, kit, rarity ladder | [docs/CHARACTER_STYLE.md](docs/CHARACTER_STYLE.md), kit: [tools/brick/BrickKit.lua](tools/brick/BrickKit.lua) |
| Blender scripts | `tools/` (`firm_kit.py`, `firm_pieces.py`, `clients_v2.py`, …) — some still untracked |
| Art references, `.fbx` exports | user's local `HatchLawyers` folder — not in git |
| What's live in Studio right now | `studio/` (read-only snapshot, see "Studio ↔ repo") — export tool in `tools/studio_sync/` |
| Studio's own in-game notes (mr.robe's machine sessions kept these) | `ServerScriptService.README` (snapshot: `studio/ServerScriptService/README.lua`) |

### What each kind of session can do
- **Local Claude Code (user's PC):** Roblox Studio MCP + blender-mcp → edit the place, build models, playtest.
- **Cloud session (claude.ai/code):** no Studio, no Blender. Can edit docs, run `tools/economy_sim.py`, and
  write Luau / Blender-Python as files for the user to paste or run. Never claim something was changed in Studio.
  Syntax-check every edited Luau file with the Luau CLI (`luau-compile --binary <file> > /dev/null`; download
  `luau-ubuntu.zip` from github.com/luau-lang/luau/releases) — it caught a `Config.lua` that didn't parse.
- **Every session, before pushing:** `python3 tools/checks/run_checks.py --luau-dir <folder with luau>` — compiles
  every Luau file, checks the real Config + Formulas (odds sum to 100, Supreme 1 in 2500, every egg has a lawyer per
  rarity, unique ids, climbing costs, the growth ratio) and runs the sim tests. GitHub runs the same on every push
  (`.github/workflows/checks.yml`): a red X on a commit means fix it before merging. New Config rules → add a
  check to `tools/checks/config_tests.luau`.

### Working efficiently (user's call 2026-10-12: save usage, never at the cost of quality)
- **One task per session.** Finish it, log it, push, stop. Long sessions re-read everything on every message.
- **Read narrowly:** grep / search first, then read only the lines you need. Use `studio/` (the snapshot) to read
  live scripts instead of pulling them through the Studio MCP. Don't re-read a file you just edited.
- **Screenshots only to check something visual** (a build, a UI layout, an effect), at most a few per task. Get UI
  positions from `execute_luau` (AbsolutePosition), not from images. Prefer one batched `execute_luau` that
  checks many things and prints a short summary over many small calls.
- **Plan before big work:** one short plan, then build. Don't build twice: claim it in SESSION_LOG first.
- **Quality is not optional:** still run `tools/checks/run_checks.py`, still playtest what you changed, still 3-way
  merge instead of pasting over Studio. Save tokens on *how* you work, never by skipping a check.
- **Short outputs:** short status messages; the SESSION_LOG entry is the record, not the chat.

## Team & ownership
- Since 2026-10-12 both users drive Claude and want one shared Claude: **any session may work on anything**, UI or
  gameplay. Original authorship, for context: crnuch's sessions built the UI/visuals, the firm redesign and the v12
  hatched-lawyer system; mr.robe wrote the core server gameplay (`ServerScriptService.Server.*`: PlayerData,
  PlotService, CaseService, LawyerService, CourtService, EvidenceCards, Main), and mr.robe's sessions built the firm
  stages, hub minigames, egg zones, incubators and the no-waiting-room flow (2026-10-12 entry).
- Changes to save data (`PlayerData`) or the core loop (`CaseService`) go in the log with a clear heads-up line.
- Both edit live in Team Create: re-read a script right before a big edit, and don't edit one someone is in.
  A multi_edit whose old_string no longer matches means someone changed it.

## Art direction — cartoony, locked in
Bright, chunky, colorful like Pet Simulator X / Steal a Brainrot / Steal an Egg: voxel tropical sim with lime
grass, orange paths with white dashed edges, wood crates, blocky palms. Look at the references before building.
- **Characters (2026-10-11): brick style** — studded bricks (`MaterialService.BrickStuds`), square eyes, chibi frame,
  one kit for lawyers + clients. Rules + rarity ladder: docs/CHARACTER_STYLE.md. Done 2026-10-11 for every lawyer,
  client, judge and the Manager (builders: tools/brick/). New characters: build them on tools/brick/BrickKit.lua and
  run them through tools/brick/Run.lua (it checks the arm rig for Shared.Puppet).
- **Window panels need `Skin.blockClicks(panel)`** (Shared.Skin; Skin.window does it): a Frame doesn't stop a tap,
  even with Active = true, so a tap on empty panel space reached the click-to-close backdrop and closed the window.
- **Fictional characters only:** no real people's names or likeness (lawyers too — four creator-parody names were
  renamed 2026-10-11).
- **Palette (RGB):** world grass 96,196,40 · plot grass 124,222,52 · leaf 70,168,34 · path orange 255,160,24 ·
  wood light 214,140,70 · wood dark 122,70,34 · floor 222,160,96 · wall cream 246,226,180 · sign green 98,205,48.
  UI: white panels, ink 40,40,52, green 98,205,48, orange 255,160,24, gold 255,200,40, red 240,70,70.
  Rarity colors come from `Config.RarityColors`.
- **Fonts (crnuch's call 2026-10-23: the reference video's UI fonts, game-wide):** **Gotham Black** for everything big
  (buttons, headings, menus, HUD, money, big moments) and **Gotham Bold** for descriptions and small print - via
  `Shared.UIFonts` / `Skin.Fonts`. Fredoka One, Luckiest Guy and Builder Sans are retired;
  `StarterPlayerScripts.Fonts` converts any a script or model still sets (opt out: attribute `KeepFont`).
  White text + thick black UIStroke on important text.
  No serif / navy / brass. **No words over the Manager's head** — user's call. Lawyers AND clients get overhead name tags (user's calls
  2026-10-09, `StarterPlayerScripts.LawyerTags`, mirrored in `src/LawyerTags.client.lua`): "Steal a Brainrot" style —
  no panel, stacked bold text with thick black outlines. Lawyers: Gold/Rainbow tier · name · rarity · Earns xN (+ case
  pop-ups). Clients (compact): name · "Rarity · Pays xN". Tags are stud-sized but clamped up close (NEAR_LIMIT).
- **UI (v3, docs/UI_STYLE_V3.md):** window bodies are plain **deep purple** (`Skin.Panel` 3A1F6B - crnuch: no gray,
  ever; inactive buttons are muted purple 6E5A96, not gray), coloured headers with diagonal light stripes, coloured side
  tabs, rarity-coloured cards, red value tags, a glint on the main buy / claim button, press ripple, breathing pictures.
  No gold hover ring (crnuch). **Pop-ups are small** (same look, about half size, each kind in its own screen slot). Build new screens on `Shared.Skin`; `StarterPlayerScripts.StyleV3` brings hand-built
  screens' buttons / panels to the same look until they're rebuilt. HUD menu tiles ONLY via `Shared.HudMenu.button`
  (never hand-placed): a 2-column grid, with the **Shop as a double-width tile on top** (`HudMenu` WIDE). Icons are PNGs
  in `HudMenu.Icons` - no emoji. Roblox's chat box eats taps on whatever is under it: windows call `Skin.holdChat`
  (Skin.window does) so it hides while they're open.
- **Effects** (`ReplicatedStorage.Shared.Effects`, mirrored in `src/Effects.lua`; textures from
  `tools/vfx_textures.py` (v2, anime style from the user's 4 reference images) + `tools/effects_textures.py` (v1);
  ids in `Models - Effects/ASSET_IDS.md`). Ladder: Rare = ICE, Epic = ENERGY orb, Legendary = FIRE tornado,
  2★ gold star layer, 3★ rainbow + energy. Bursts: rare/merge/rainbow/legendary/win/tier. Use
  `Effects.aura / burst / ambient / guiBurst`; don't hand-roll emitters (the old plain sparkles are gone). Keep
  LightEmission ≤ 0.3 (the yellow floor eats additive sprites), burst Brightness ≤ 1.4 (stacks clip to white),
  aura lights dim. Part-parented ambient emitters use Surface/Outward. **Test at a high graphics level**
  (`settings().Rendering.QualityLevel` in the Client) — Studio's Automatic level throttles particles so hard
  that effects look missing. A ViewportFrame skips Transparency = 1 parts *and their decals* (use 0.99).
  Egg machine effects: `require(game.ServerStorage.EggMachineFx:Clone()).apply()`.
- **Zone lighting has ONE owner (2026-10-20): `StarterPlayerScripts.Ambience`** (presets in `Shared.AmbiencePresets`,
  docs/AMBIENCE.md). Never set zone lighting / Atmosphere from the server or a second script. A one-off effect that
  takes the lighting (like TravelFx, the hatch stages) saves + restores it and marks itself (player attribute
  `Traveling`, or `HatchCC` on the camera) so Ambience stays hands off; add a new marker there if you add one.
  Keep a zone's colour in the haze + particles, not the ambient light (a green ambient turned the orange path yellow).
- **STUDS = GROW A GARDEN STUDS ON EVERYTHING, AS A MATERIAL (crnuch + partner 2026-10-26, supersedes the raised
  studs below): [docs/ART_STYLE_STUDS.md](docs/ART_STYLE_STUDS.md) top section.** A half-stud grid of small
  rounded-square studs on every face. Live: `MaterialService.BrickStuds` (StudsPerTile 1, GaG maps) + the Plastic
  override, so every Plastic part is studded; smooth = SmoothPlastic / Neon / Glass. Raised StudTop tiles OFF
  (`StarterPlayerScripts.Studs` disabled). Blender renders: `gagstuds.apply_all()`; no modelled studs (`ohstuds.ENABLED`).
- **STUDDED BRICK WORLD (crnuch's call 2026-10-18; the raised-stud part is superseded, the shape rules stand).**
  Real raised 3D studs (not textures) on terrain, roads, roofs, platforms, props; one stud scale everywhere; reusable
  stud assets from Blender; decorative studs separate from collision; LOD for distance + phones. Never smooth the
  geometry or drop the studs; no plain Roblox parts, no smooth low-poly. Read that doc before building anything.
  **Later 2026-10-19 (crnuch's Ocean Shore v2 brief): classic Roblox studs, NOT LEGO.** Cohesive terrain meshes with
  studs on broad terrain + structural surfaces; smooth water, glow and selected natural details stay unstudded; no
  island built from hundreds of stacked small bricks. Ocean Shore v2 is the APPROVED benchmark (2026-10-19,
  ART_STYLE_STUDS.md); the other islands get redesigned to it one at a time when crnuch asks.
- **MODEL OVERHAUL (crnuch's calls 2026-10-24): every map model gets remade** - trees, hub buildings, the portal, firm
  stages, props, and the six islands too. Built in Blender as **MESHES** (crnuch uploads them; studs kept), not
  stacks of Parts - more detail (bevels, trims, layered canopies) for far fewer parts. Map first; characters, eggs and
  bosses later. Benchmark first (a tree family, the portal, one firm building), approved from renders before anything
  goes in. Reference stills: `references/models/` (PS99, Fisch, Steal an Egg - from the Codex research's videos).
  **Studs stay LOW (crnuch 2026-10-24: "i dont want the studs to be protruding so much on anything"):** since
  2026-10-26 they're the flat GaG stud material (above), so models get no modelled studs; export meshes with
  box-projected UVs (1 unit = 1 stud) so the material's studs line up with the Parts'.
  **Bushes / hedges are ONE solid green** (crnuch 2026-10-24: the two-tone shade + sunlit-top split "looks like two
  different colours"): `ohkit.leafy` makes one lumpy mesh, the lighting does the shading. "Skip importing and just
  model everything" (crnuch 2026-10-24): model the whole map first, export / upload later. Shared helpers:
  `ohkit.py` (primitives, foliage, renders), `ohbuild.py` (windows, doors, columns, roofs), `props.py` (the prop kit).
  Big flat tops (podiums, decks, plazas) get PREVIEW studs only (`ohbuild.studtop`); in the game the Studs system lays
  them on StudTop surfaces. A MeshPart takes at most 20k triangles: `ohkit.stats()` warns.
  **Nothing floats, nothing pokes through (crnuch 2026-10-25: "detached or overlapping a lot of pieces"):** every piece of
  a model must touch the rest of it or the ground - run `tools/blender/overhaul/check_models.py` (0 floating pieces is
  the bar; add new models to its list; `-- zfight` lists coplanar two-colour faces that will flicker - 0 since 2026-10-25, keep it there).
  Review renders of every model: `audit_views.py`.
  **Nothing runs into anything else either** (crnuch 2026-10-25: buildings overlapping each other / the cliffs): `check_models.py
  -- clip` (awnings, signs, windows ... buried in another part: 0) and `check_islands.py -- <island>` (a placed model running
  into the cliffs, another model or a tree, 0.4+ above its base). The island runners keep the v2 frame's cliff columns, ring
  plants and loose dressing off every landmark's real footprint (`island_kit.landmark` / `dressing` / `clear_colfn` /
  `clear_plant`): wrap any new landmark builder with `IK.landmark`.
  **No silhouettes that read rude** (kids' game; crnuch 2026-10-25: the Pizza Palace's round towers): a tall round shaft
  never ends in a rounded / flared cap with a ball - give towers square bodies or pointed roofs, and check the four views. Audit + fix order: docs/VISUAL_AUDIT_2026-10-25.md. Characters / statues made of overlapping shapes are FUSED per colour
  (`ohkit.fuse`: a voxel union, no seams), with eyes / noses / collars half-sunk into the surface.
- **Builds (until the stud rollout lands):** Parts are Plastic with `TopSurface = Studs` (Ground, Plaza, Trees,
  IslandDecor, EggPads — Smooth tops or textured MeshParts look out of place); that flat texture is now only the
  far-distance fallback, not the finished look. Bright world colors (see `tools/firm_pieces.py` "v4" palette),
  anchored, chunky — every player gets a firm, ×8 per server.
  Studio's command bar caches required modules: after editing a ModuleScript, re-require a fresh clone.
- **Z-fighting (flicker where Part faces overlap):** `ReplicatedStorage.Shared.ZFight` finds and fixes it (`scan` / `fix`,
  per model - models stored at the same spot clash with each other). Every Part builder ends with up to 3 `fix` passes on
  what it built; FirmBuilder and the minigame Scene run it at runtime. Same-colour BrickStuds faces count too (offset stud grids).
- **No z-fighting (bug report 6, 2026-10-16):** two block faces in the same plane with different colours flicker.
  `ServerScriptService.Server.ZFight.fix({ model })` nudges them apart; every Studio builder in tools/ ends with it and
  FirmBuilder runs it on each firm. New builders / hand-built models: run it on what you built.
- mr.robe's realistic restyle is **archived, not deleted**: `ServerStorage.Templates.LuxuryFirm` (953 parts →
  future top firm tier) and `ServerStorage.ArchivedVisuals` (skyline, sidewalks/lampposts, planters).

## Studio layout
- `ReplicatedStorage.Shared.Config` — every tunable number. Deep-frozen. Shared by game + sim.
- `ReplicatedStorage.Shared.Formulas` — pure math (winChance, payout, trainCost, clientInterval,
  expectedIncomePerSecond, rollSkin/rollSkinId, skinPayoutBonus, formatCoins). Rolls take a `Random`.
- `ReplicatedStorage.Shared.SkinLook` — dresses an NPC in a skin; `showInViewport` for previews.
- `ReplicatedStorage.Shared.MutationFx` — the mutation sequence (2026-10-21): a cut to the Mutation Lab stage, the three
  lawyers pulled into the capsule, a coil-arc charge with the exact chance, then the tier reveal (recolour + aura,
  "SHINY!" / "DIAMOND!" / "COSMIC!") or a soft-blue fizzle where they run off. Borrows camera / lighting / HUD and gives
  them back (marks itself with `HatchCC` + y > 2000 for Ambience). Test hook: `opts.pauseAt` + `MutationFx.resume()`.
- `ReplicatedStorage.Shared.UpgradeFx` — the LAWYERS panel's office-upgrade celebrations (1 level small, MAX /
  UPGRADE ALL bigger with the number of levels, max level = whole-panel celebration). The panel passes it hooks.
- `ReplicatedStorage.SkinModels` — rigged R15 model skins (e.g. `LawyerSkin_Legendary`). The 18 Epic / Mythic /
  Supreme lawyers (2026-10-13) are brick Parts built in Blender: `tools/blender/lawyers_top.py` (on
  `tools/blender/brickkit.py`, a Python twin of BrickKit) → `tools/zones/lawyers_top.json` →
  `tools/zones/BuildLawyersTop.lua` (plain Parts, so any Studio can run it). **Mythic is built 1.3× and Supreme 1.6×**
  (user's call: bigger than Legendary; 7-13 studs tall, at desks too). Moving bits (wings, tails, orbiting planets,
  halos) carry `FxKind` (rot / osc / bob) + `FxAxis` / `FxPivot` / `FxAmp` / `FxRate` / `FxPhase` / `FxSize`
  attributes; `Shared.Puppet:apply` plays them (the hatch reveal, desks via `DeskLife`).
- `ReplicatedStorage.Animations.CarryEggs` — the egg-carry arm pose (made in Blender: `tools/blender/carry_anim.py`
  → `tools/zones/BuildCarryAnimation.lua`; child `Source` = the KeyframeSequence). Played by
  `StarterPlayerScripts.CarryPose`. Published by crnuch as `rbxassetid://86324090376520`. **Animations must be
  published from the place owner's account (crnuch, user 2234491534)** — an upload from mr_blox174 fails to load.
  **The same goes for meshes and images (checked 2026-10-12):** anything the game loads must be uploaded by crnuch.
- `ReplicatedStorage.Bosses` — the zone boss models (animation groups with Joint / Parent attributes; Blender:
  `tools/blender/bosses.py` → `tools/zones/BuildBosses.lua`). `Server.BossService` runs them (state in
  `ReplicatedStorage.BossStates`, `Remotes.Bosses`), `StarterPlayerScripts.Bosses` draws them; `Config.Bosses`.
  Sounds: `rbxasset://sounds/swoosh.wav` is NOT approved for this place - use the game's licensed ids.
  **Attack animation overhaul (2026-10-19, docs/BOSS_ANIMATION.md):** attacks are Blender CLIPS
  (`tools/blender/boss_anims.py` -> `Shared.BossAnims`, generated; the client cross-fades them with its POSES), checked
  for clipping per frame and for timing against Config by run_checks. **Crowd add-ons** (`Config.Bosses.List[n].Crowd`,
  crnuch's call): with 2+ players a boss also aims a warned ranged attack at up to 2 others; 1 player = no change.
  **Bosses spare a player until they've hatched a bought egg** (`Config.Bosses.SpareTutorial`, 2026-11-03: the
  tutorial's egg trip). All six bosses are on clips since 2026-10-20 (the last three by mr.robe's session). A boss that takes turns has a clip
  set per attack (`windup_Pull`, `attack_Ring`, ...: the Eclipse); `Crowd.On` ties an add-on to one attack kind.
- `ReplicatedStorage.EggModels` (v5 meshes) + `Shared.EggLook` — every egg the game shows (zones, loose, carried, the hatch)
  comes from `EggLook.build(egg, golden, height, simple)` / `EggLook.buildHatch`. The hatch (StarterPlayerScripts.Eggs, v5) plays in the
  world at the incubator for every rarity (`Shared.HatchFx` = the VFX kit + rarity ladder, `Shared.Incubator` = the
  incubator's Blender clips from `ReplicatedStorage.IncubatorAnims`; `Remotes.HatchShow` lets others watch). Firms clone
  `ServerStorage.Templates.IncubatorV5`. Made in Blender, uploaded by crnuch: docs/EGGS_V5.md.
  Epic adds lightning. **Mythic and Supreme cut to a stage of their own** (`HatchFx.stage`, built client-only at
  y = 3000, with the local Lighting changed and restored): Mythic = crimson arena (fissures, braziers, blood moon),
  Supreme = celestial sanctum (time-stop, screen crack, rainbow pillars, a giant halo, stars + aurora), then a
  "MYTHIC!" / "SUPREME!" title card with the odds. `Remotes.HatchAnnounce` (EggServer) puts a banner on everyone
  else's screen for a Mythic / Supreme. Preview any of it with the admin `/hatch mythic food` etc.
- `Workspace.Hub.TravelPortal` (tag `TravelPortal`, from Blender: `tools/blender/travel_portal.py` →
  `tools/zones/BuildTravelPortal.lua`) + `ServerScriptService.TravelServer` (`Remotes.Travel`) + `StarterPlayerScripts.Travel`
  (the TRAVEL tile + travel map): zone travel since 2026-10-13; replaced the six `Hub.ZoneTeleports` pads (archived in
  `ServerStorage.Old_ZoneTeleports`). No travel while carrying eggs (`Config.Zones.Travel`). Portal v2 (mr.robe's
  references): a sci-fi pad + light column + floating halo (FloatRing1-3 turned by the client). The trip itself is
  `Shared.TravelFx`: one animation per destination, growing down the lane (zone 1 a beam-up ... Space Base a hyperspace
  tunnel flight); it sets a local `Traveling` attribute (Bosses.client skips its ragdoll meanwhile).
- `ReplicatedStorage.Studs.Tiles` + `StarterPlayerScripts.Studs` (2026-10-18): the RAISED studs (docs/ART_STYLE_STUDS.md).
  **Disabled 2026-10-26** (the GaG stud material replaced them; re-enable the script to bring them back). Tag an up-facing part `StudTop` and the client lays Roblox-shaped 3D stud tiles on its open top cells near the
  camera (no collision, nothing replicates); `Config.Studs`. Covered cells are found from part bounds, not rays
  (most firm parts are CanQuery off). Tiles from `tools/blender/stud_tiles.py` -> `tools/zones/BuildStudTiles.lua`.
- `ReplicatedStorage.Briefcases` — the Carry upgrade's briefcase models (`Config.Zones.Carry[n].Model`), worn on the
  back via CarryPose. Made in Blender: `tools/blender/briefcases.py` → `tools/zones/BuildBriefcases.lua`.
- `ReplicatedStorage.Remotes` — mr.robe: CaseResult, TrainLawyer, UpgradeDesk, AttendCourt, AnswerEvidence.
  Ours: EggHatched, MarkSkinsSeen, AssignClient, PlaceLawyer, MergeLawyers, MergeSelected, CancelLawyerChange,
  OpenLawyerPicker, HatchShow, HatchAnnounce. Local bindables: `LawyersUI` (open the LAWYERS panel), `SkillsUI` (open Skills).
  (TrainLawyer now upgrades an OFFICE; UpgradeDesk just answers "offices upgrade with their level".)
- `ServerScriptService`
  - `Server.*` — mr.robe's gameplay (above) + ours: `FirmBuilder`, `DeskService`.
  - `Eggs.EggServer` — egg rolls, equip, sell duplicates, NEW-badge count.
  - `Dev.EconomySim` (+ disabled `RunEconomySim`) — authoritative 24 h economy sim.
  - `AdminCommands` — chat commands for crnuch + mr_blox174 (and anyone in a Studio playtest): `/hatch <rarity> [egg] [golden]`
    (a preview hatch, nothing saved), `/eggs <count> [egg] [golden]`, `/coins <amount>`, `/island <name>` (visit a
    redesign island), `/islands on|off` (Studio only: egg zones on the islands), `/help` (`;` works too).
- `StarterPlayerScripts` — ours: `Eggs` (hatch screen, odds board, egg bob), `Lawyers` (THE lawyer screen; v3
  2026-10-23: two side tabs - OFFICES = office cards with one UPGRADE / EQUIP button each, tap a picture for the
  details pop-up (MAX / SKILLS / UNEQUIP / SWAP); MY LAWYERS = lawyer cards, pick one for EQUIP IN OFFICE N / SELL /
  LOCK; `SkinInventory` is disabled), `Fonts`, `StyleV3`, `ClientWalk`, `AssignClients` (only the [E] prompts now), `Guide`.
  There is no office card at the bottom of the HUD any more. mr.robe's logic, our styling: `Hud`, `Courtroom`, `DeskProgress`.
  `Intro` (2026-12-14): the new-player intro cutscene (`Config.Intro`; SKIP button; CaseService holds the first client
  via player attribute `IntroPlaying` until `Remotes.IntroDone`) + the spawn-camera fix for every spawn at the firm.
- `ServerStorage.Templates` — `FirmKitParts` (the firm as Plastic Parts, preferred), `FirmKit` (old textured
  meshes, fallback), `Clients` (9 block-style clients),
  `NPC` (blocky fallback for Epic/Legendary clients), `LuxuryFirm` (archived). `Firm` (old closet office) is unused.
- Design pass 2026-10-16: `Workspace.IslandEdge` (beach, docks, boats, far islands: `tools/blender/island_edge.py`),
  `ZoneLandmarks.Pillars` (BuildLanePillars), `StarterPlayerScripts.WorldLife` (client-only motion). **Sign styles:**
  wayfinding = brown wood board + white text; attractions = black panel + gold LuckiestGuy text + bulbs.
- Art pass 2026-10-16 (docs/ART_REMODEL_BRIEF.md): `Plots.PlotN.LotSign` (shown on empty plots only - PlotService hides it
  on claim) and `Workspace.ZoneLandmarks` (statues on the License gates; re-run `tools/zones/BuildZoneLandmarks.lua`
  after a BuildLane re-run). Hub Shop / Mutation Machine / gate / fountain: `tools/zones/BuildHubLandmarks.lua`.
- `Workspace.Hub` — Street, Plaza (the lane's entrance on its south edge; `EggFountain` in its centre and the
  `BoardwalkGate` on its north edge, both from `tools/blender/hub_landmarks.py` -> `tools/zones/BuildHubLandmarks.lua`;
  the Arcade Pier past the Big Case terrace ends in a lighthouse - art pass 2026-10-16, docs/ART_REMODEL_BRIEF.md), no egg machines any more (all six eggs
  are sold in the zones; the machines + egg terrace are in `ServerStorage.Old_HubEggMachines`), BigCaseBelt, SpecialSpots (the
  Gavel Bonk / Lucky Briefcase minigames), ZoneTeleports, Palms. `Workspace.Plots.Plot1–8`.
  Front/door = local −Z; plots are rotated to face the street (two rows facing the street along x, z = 0).
- `Workspace.Zones` (2026-10-12, the lane from docs/ZONES_REFERENCE.md): one walled lane starting at the plaza's
  south edge (0, 0, -80) and running south to z -2554, between the halves of the south row of firms (it replaced the
  hub's egg store; BuildLane builds along -X and turns it into place with `PLACE`). It holds SafeZone, the six zones BriefcaseBay, PetPark, BrainrotBoulevard,
  FoodCourt, OceanShore, SpaceBase (each with Floor / Walls / Path / Chevrons / WallDecor / FloorClutter / EggSpots /
  Arrival, + the License gate into the next zone), LaneEnd and LicenseOffice. Hub teleports: `Hub.ZoneTeleports`
  (one pad per zone). Renders of zones 3-6: `art/zones/` (tools/blender/zone_render.py).
  - **Build:** `tools/zones/BuildLane.lua`; decorations come from `ServerStorage.ZoneDecorLibrary`, which is built
    from Blender (`tools/blender/zone_decor.py` → `tools/zones/BuildDecorLibrary.lua`). Add a zone by adding to
    `ZONES` in the builder and to `Config.Zones.List`.
  - **Runtime:** `Server.ZoneService` + `StarterPlayerScripts.Zones`. Each zone's `OddsBoard` (tag `ZoneOddsBoard`, attr `Zone`) is drawn by the Zones client: exact odds, golden odds, and the Lucky Eggs odds for pass owners. The old islands are archived in
    `ServerStorage.Old_Zones`.
- UPSTAIRS ROOMS (2026-10-13, `Config.Floors`): `ServerScriptService.FloorRooms` stands 8 Blender room sets
  (`ServerStorage.Templates.FloorRooms`, from `tools/blender/floor_rooms.py`) on the front building's upper floors by
  stage (`Config.Floors.Slots`) and runs them; panels `StarterPlayerScripts.Floors`; lasting bonuses
  `Server.FloorBonuses` (through `FirmFeatures.buffSources`). The Supreme Tower is hollow (its bands are floors).
  New building fronts must keep the rooms' slots clear (or move the slots).
- WORLD REDESIGN IN THE PLACE (2026-10-19, user's call "just build them"): `Workspace.WorldRedesign` holds the redesign
  hub + all six egg islands as studded Parts (~120k), east of today's map (hub at (3600, 150, -1200), islands on a ring of
  760). Built by `tools/zones/BuildRedesignIsland.lua` from `tools/zones/redesign/<Island>.json` (exported from the Blender
  build scripts by `environment-redesign/kit/export_island.py`). Visit with admin `/island <name>`. **Since 2026-10-20 the six
  islands are the V2 versions** (Ocean Shore v2 = crnuch's benchmark, Briefcase Bay v2 = crnuch's, Pet Park / Brainrot
  Zone / Food Court / Space Base v2 = mr.robe's session on the shared frame `environment-redesign/kit/hl_v2.py`); the v1
  island models are kept in `ServerStorage.Old_WorldRedesign_v1`. **The hub is v2 too since 2026-10-20** (`environment-redesign/central_hub_v2/`: crnuch's approved layout in the classic kit; its example firms are not exported); v1 hub in storage.
  **Wired behind a switch (2026-10-20), and the switch is ON (mr.robe's call 2026-10-20, "turn it on"):**
  `Config.Zones.Islands.Enabled = true` = eggs / Travel / RETURN HOME on the islands; set it false to go back to the
  lane. `Server.ZoneMap` decides the map (the lane `Workspace.Zones`, or `Workspace.IslandWiring` when on);
  ZoneService (eggs), TravelServer (trips + each island's RETURN HOME portal, which sends you home WITH your eggs) and
  BossService (since 2026-10-20: each boss walks its island's `BossAreaMin` / `BossAreaMax` box from its `BossStart`
  pad) read through it. `Workspace.IslandWiring.<ZoneId>` = EggSpots / Arrival / ReturnHome / OddsBoard + those boss
  attributes per island, built by `tools/zones/BuildIslandWiring.lua` from the islands' layout JSONs (re-run it after
  rebuilding an island). In Studio, admin `/islands on|off` flips it for a playtest. No hub firms yet.
  Before-wiring copies: `ServerStorage.Backups_2026-10-20`, git tag `backup-2026-10-20-before-island-wiring`.
  environment-redesign/README.md has the details.
  **ALL SEVEN ISLANDS (hub included) are the OVERHAUL MESHES since 2026-10-26**, phone / tablet budget versions (crnuch
  imported the .fbx; tools/zones/overhaul/README.md): `WorldRedesign.<island>` = MeshParts (Plastic = GaG studs through
  their UVs; plants / glow don't collide or take raycasts, small props box collision, ground + buildings precise). The
  hub's copies of the pieces HubMap moves carry the `HubLookalike` tag (parked at start, as before). Part versions in
  `ServerStorage.Old_WorldRedesign_Parts`; the kit models wait in `ServerStorage.Overhaul.Models`. New .fbx imports get a
  new file name each time (Studio's importer reused an old file of the same name).
  **The OLD MAIN ISLAND is archived (crnuch's call 2026-10-26):** its scenery (Ground, IslandDecor, Shrubbery, IslandEdge,
  ZoneLandmarks, Baseplate, the Hub's street / plaza / trees / fountain, `ArcadePier.Pier`, the zone lane `Zones.<zone>`,
  the License Office shell) is in `ServerStorage.Old_MainIsland` (each folder's `From` attribute = where it came from).
  Left in Workspace only what `Server.HubMap` moves onto the v2 hub: Plots, HubSpawn, `Hub.{TravelPortal, ShopStall,
  MergeMachine, BigCaseBelt, Leaderboards, SpecialSpots}`, `ArcadePier.Booths`, `Zones.LicenseOffice.Counter_*`. So the
  descriptions of the Hub / lane / pier below are history; turning the islands or the hub switch OFF needs that archive
  moved back first.
- ARCADE PIER (2026-10-13): `Workspace.ArcadePier` north of the hub (the land ends at z 168), booth games run by
  `ServerScriptService.ArcadeServer` (+ `Games`), `StarterPlayerScripts.Arcade`, `ReplicatedStorage.ArcadeClient`,
  `Config.Arcade`. Map from Blender (`tools/blender/arcade_pier.py`). See src/Arcade/README.md.
- Firm: `Server.FirmStages` (6 front buildings by size/prestige, rooms sold on the lawn by `Server.FirmFeatures`),
  two incubators per firm (`Firm.Incubators`, tag `Incubator`) where the waiting room was (a narrower front has its own
  spots: `FirmStages.INCUBATORS`, e.g. inside the Dingy Shack); office tiers recolour the kit desk (`Server.DeskLook`,
  extras only in its free spots); **since 2026-10-27 the fronts + hall are crnuch's overhaul MESHES**
  (`ServerStorage.Overhaul.Models.firms / shack / hall`, pivots set by `tools/zones/InstallFirmMeshes.lua`), which come
  out MIRRORED across the aisle vs the firm-local layout: Parts built with them use `Build.mx = -1`, and the Front's
  `MirrorX` attribute (-1) flips anything else placed by firm-local x (FloorRooms' slots, the ManagerSpot); **no waiting room** —
  clients walk from the street straight to a free lawyer (`FirmBuilder.routeToDesk`).

### Never rename (scripts look these up)
`Firm`, `SpawnPoint`, `Sign` › `Label`, `DeskN` (tag `Desk`, attr `DeskIndex`), `HireSlotN`, `LawyerSpot`,
`ClientSpot` (NPCs stand on the spot's bottom face), `ManagerSpot`, `UpgradeSpot`, `TakeCase` prompt,
`Incubators` / `IncubatorPrompt`, `Zones.<Id>.EggSpots` / `Arrival`, `LicenseGate`, `UpgradePrompt`, `TeleportPrompt`,
`<Machine>.StandTop.RollPrompt`, `Egg`/`Shell`, `Sign` (egg machine), `OddsBoard.SurfaceGui`,
character parts `Head`/`Torso`/`Left Arm`/`Right Arm`/`Left Leg`/`Right Leg`/`HumanoidRootPart`,
client ids in `Config` (see docs/CLIENTS.md), skin model names in `SkinModels`.

## Game rules that code must respect
- Lawyers on a case are never moved mid-case: unseat/replace requests on a busy office are QUEUED and applied when
  the case ends; after a case (and after placing) auto-assign leaves the office alone `Config.Case.RestAfterCase` s.
- Server-authoritative: payouts, rolls, pity, levels, unlocks. Never trust client-sent amounts or results.
- Save schema: **v21 live** (2026-11-02: `Eggs.PickTokens` for the pick-a-lawyer items + optional `Zones.Carried[i].Mut`;
  v19 / v20 were the cash-pass claims + VIP). v18 (2026-10-13) added `data.Floors`, the upstairs rooms. v18 also carries the
  lawyer mutations + selling (live since 2026-10-16; that step adds nothing - `Stars` now means the MUTATION tier,
  1 Normal / 2 Shiny / 3 Diamond / 4 Cosmic, nothing rewritten; new optional `Lawyers[uid].Locked`).
  (v14 firm areas, v15 minigames, v16 egg zones, v17 the economy pass's `Eggs.RunOpened`.) Never reuse a
  migration number that has shipped. `PlayerData`: `Lawyers` by uid, `Desks[i] = { Level, Lawyer }`,
  `Zones = { License, Carry, Speed, Carried }`. Before adding any saved field: bump `SCHEMA_VERSION` and add a
  `MIGRATIONS` entry.
- **Mutations replaced merging (user's calls 2026-10-13):** the Mutation Machine (`Hub.MergeMachine`, the old Lawyer
  Merger; `Remotes.MergeSelected`) takes 3 of the same lawyer + tier and TRIES for the next tier
  (`Config.Lawyers.Mutations[t].Chance`, shown first); a fizzle takes all 3 (never leaves you with no lawyers).
  Hatches can roll a mutation (`HatchMutation`, golden eggs more). A mutation is shown by RECOLOURING the whole lawyer
  (`Shared.MutationLook`, called by `SkinLook.dress(model, id, stars)`; preview: `tools/blender/mutation_preview.py`),
  plus a lasting effect layer per tier (`Effects.mutationAura`, tag `FxMutation`: Shiny = gold glints + a sweep,
  Diamond = crystals + frost + a ring, Cosmic = a tilted orbit + stars + a dark-matter haze). Selling + locking:
  `Remotes.SellLawyers` / `LockLawyer`, `Config.Lawyers.Sell`; a locked lawyer can't be sold OR mutated.
  **Mutation eggs (crnuch 2026-11-02):** besides golden, zones spawn rare DIAMOND / COSMIC eggs (`Config.Zones.MutationEggs`)
  that always hatch that tier; they are golden eggs with `Mut` 3 / 4 (attribute, carried entry, "Pet*3" in `Carried`).
  **A pick working a case is WAITED for, never refused or pulled out (2026-10-21, mr.robe's "they don't work"):**
  offices are almost never idle, so `LawyerService.mergeSelected` waits (up to `Config.Lawyers.MutateWait`) for the
  picks' cases to end, holding the picks' free offices (`CaseService.hold`) so no new client sits down, then rolls;
  `MergeSelected("cancel")` stops a wait. The menu (`StarterPlayerScripts.Merger` v3, Skin window, live 3D pods) shows
  the wait + CANCEL, then `Shared.MutationFx` plays the sequence on `ReplicatedStorage.MutationLab` (Blender:
  `tools/blender/mutation_lab.py` -> `tools/zones/BuildMutationLab.lua`), cloned client-only at y = 3400.
- DataStores ARE reachable from Studio on this place now (saves persisted between playtests on 2026-10-11/12).
- The word "lose" never appears on screen; mistrials are soft blue, never red. Odds board shows exact odds.
- The prestige reset is called **"Rebirth"** on screen (user's call 2026-10-16); "Supreme" means only the top rarity
  (and the "Supreme Tower" firm). Code names (`PrestigeService`, `Supreme.client`) stay.
- **Shop v4 (2026-11-02):** featured offer per player, CASH JOURNEY as numbered steps, passes vs repeatable top-ups;
  every shop item needs a Blender picture in `ArtAssets.Shop` (tools/shop_icons.py; run_checks checks it). Bigger Firm
  is not being built (crnuch): it stays Id 0 / off the shelf.
- Robux (user's call 2026-10-12, keeps the `Config.Shop` products): passes (2x Cash, Lucky Eggs, Speedy Cases,
  Bigger Firm) and products (coin packs; since 2026-11-02 PICK A LEGENDARY / MYTHIC / SUPREME - the buyer chooses the lawyer,
  crnuch's call, replacing 3 Rare Eggs) are allowed. Anything paid that's random must show its exact
  odds (Lucky Eggs: the boosted odds). Fictional clients only — no real people or brands.
- All numbers come from `Config`; never hard-code a tunable in a script. Retune → see docs/ECONOMY.md.
  Never change `Payout.Growth` / `Training.Growth` without running the sim — their ratio sets the whole curve.

## Studio MCP gotchas
- Edits only work in **Edit mode**. A playtest (anyone's) blocks edits and hides server scripts — ask to stop it.
- Keep screenshots few; heavy screenshot timeouts have dropped the MCP connection.
- Screenshots are upscaled (~1920×1000 vs real ~1274×664): get click targets from `AbsolutePosition` via
  client `execute_luau`, not from the image.
- DataStores: Studio API access is ON for this place (2026-10-12) — playtests read and write REAL saves of the
  test accounts. Back up a save before resetting it (mr.robe's was backed up as `Backup_Player_11776753629_<time>`).
- Edit-session `require` caches failures; test module changes in a playtest or require a fresh clone.
- The Studio MCP's own `execute_luau` runs in a separate VM: during a playtest, `require(PlayerData).get(player)` from
  it returns nil. Parent a temporary Script in the Server datamodel instead (it shares the game's modules).
- **After an .fbx import, move the raw import model out of Workspace** (ServerStorage): the importer drops it in
  unanchored with collision on; 18 forgotten island imports ran server physics at 2 FPS (2026-11-01).
- Stopping a playtest from MCP sometimes doesn't take; ask the user to press Stop.
- A Client `execute_luau` that is still running when anything changes `CameraType` gets it reset by the tool
  ("Resetting from Custom back to Scriptable"), so a cutscene's camera breaks or stays stuck. Keep client calls short
  (trigger, return) and wait in a *Server* call; to move the camera yourself, do it in `task.delay` after the call returns.
- Roblox doesn't draw see-through parts behind a `Glass` part: a glow inside a glass tube vanishes. Use
  see-through SmoothPlastic (+ Reflectance) for "glass" that has something glowing inside.
- `screen_capture` takes ~10 s to return and shoots when it starts: to catch a moment, put a mouse-input `wait` of
  the right length just before it (and don't think between the calls). Client code that takes the camera: start it
  with `task.delay` from execute_luau so the call has returned first.
- Studio must be the front window during a playtest you watch: in the background RenderStepped pauses (hatch
  cameras freeze, the screen goes white). Chat commands: `TextChatService.TextChannels.RBXGeneral:SendAsync(";hatch …")`.
- Test coins/skins: during play, parent a temporary Script in the *Server* datamodel (it shares PlayerData).
  Never leave test scripts in the edit place.
- Wrap world edits in ChangeHistoryService recordings so they're one undo step.
- Luau: a line starting with `(` right after a call is parsed as a call — assign to a local first.
- Requiring `Shared` modules in the sim: clone `Shared` + sim first to dodge module caching.

## Blender
blender-mcp: `claude mcp add blender -s user -- ~/.local/bin/uvx blender-mcp` (Blender 5.2 + BlenderMCP add-on;
the user clicks "Connect to Claude" in the N-panel). Use it for smooth/organic meshes. Export `.fbx`; **the user
imports** into Studio (Studio MCP can't upload local files), then Claude swaps parts into templates.
1 Blender m = 1 stud, transforms applied, characters face −Z. Full rules: docs/BLENDER_BRIEF.md.
- **Every model is made in Blender** (user's call 2026-10-13): props, buildings, characters, portals, icons' art —
  no more hand-placed Studio parts or procedural Luau builders for new models. Pipeline: a `tools/blender/*.py`
  script builds it (brick blocks) → JSON in `tools/zones/` → a `tools/zones/Build*.lua` makes studded Parts in
  Studio (or `.fbx` / meshes uploaded by crnuch). Cloud sessions can run Blender too: `pip install bpy==5.2.2` in a
  venv (Python 3.13) + `apt-get install libegl1 libgl1 libegl-mesa0 libgl1-mesa-dri libgbm1`, then render with
  `EGL_PLATFORM=surfaceless` (Workbench, Cycles and EEVEE all work headless).
