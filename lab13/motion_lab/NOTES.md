# Motion Lab: lab notes

> Answers written from the code and the Flutter docs. Items marked **(check on device)** are
> things you should confirm yourself by running the app once before you hand in.

## Part 1: Setup
1. **First question of the decision tree** (docs.flutter.dev/ui/animations → "How to choose which Flutter animation widget is right for you"):
   "Is my animation more like a drawing, or can I build it from Flutter widget primitives?"
   Drawing → Rive / Lottie. Widgets → code, then implicit vs explicit.
2. **Three rows that use a controller even though I never create one:** 3 · Pre-canned (`PageTransitionSwitcher`,
   `OpenContainer`, route transitions run on route controllers), 8 · Shared element (`Hero` flies on the route's
   animation controller) and 10 · Animated list (`AnimatedList` creates one controller per inserted/removed item).
3. With `timeDilation = 5.0` the **page route transition** (MaterialPageRoute push/pop), ripples and the FAB/dialog
   animations also become slow, because they all run on tickers that follow the scheduler's time dilation. **(check on device)**

## Part 2: Implicit and tween
- **AnimatedAlign + easeOutBack:** the icon overshoots the end side a little and settles back, which feels springy.
- **Counter key:** with `ValueKey(count)` AnimatedSwitcher sees a *different* child each time and animates. Without
  the key the new `Text` has the same type and key as the old one, so AnimatedSwitcher thinks nothing changed and
  the number just changes with no transition.
- **Tapping the FAB twice quickly:** the box does not jump or restart; it **turns around from where it is**.
  An implicit animation always starts from the value currently on screen, not from the old target.
- **begin: 0.5:** `begin` is only used on the very first build. After that the widget animates from the current
  value to the new `end` and `begin` is ignored.
- **Curve that passes the end point:** `Curves.elasticOut`. It is still a tween between two values: the curve returns
  t' slightly above 1 and `Tween.transform` extrapolates (begin + (end − begin) · t'), so the value passes `end`
  and comes back. (`bounceOut` bounces but stays between 0 and 1.)

## Part 3: Explicit, staggered, physics
- **No dispose:** after Repeat + back, the console shows
  `_ExplicitDemoState#xxxxx(ticker active) was disposed with an active Ticker.` The line that causes it is the
  missing `_controller.dispose();` in `dispose()`. **(check on device)**
- **Damping 12 → 30:** with 12 the card overshoots and wobbles (underdamped). With 30 it glides back with no
  overshoot (overdamped, slower). Critical damping = 2·√(180·1) ≈ **26.8**, so any damping ≥ 26.8 gives no overshoot.
- **Parts at the same time:** width (0.25–0.60) and border radius (0.50–0.80) overlap in 0.50–0.60; radius and colour
  (0.75–1.00) overlap in 0.75–0.80. Strictly sequential: opacity `Interval(0, .25)`, width `Interval(.25, .5)`,
  radius `Interval(.5, .75)`, colour `Interval(.75, 1)`.
- **AnimatedBuilder vs setState in addListener:** AnimatedBuilder rebuilds only its `builder` subtree on every frame.
  `setState` in a listener marks the whole State dirty, so `build` of the entire screen (Scaffold, AppBar, buttons…)
  runs on every frame.

## Part 4: Hero, motion, lists
- **Same tag twice on one screen:** `There are multiple heroes that share the same tag within a subtree.` It is thrown
  when a navigation starts (push/pop), at the moment Flutter collects the Heroes for the flight, not when the screen is built.
- **removeItem needs a builder:** the data is already removed from `_items`, but the row must stay visible while it
  fades and shrinks. The list can't ask `_items` for it any more, so you give it a builder that draws the removed item once more.
- **SharedAxisTransition** says "these screens are neighbours in space" (steps of a flow, e.g. onboarding or a settings
  wizard, going forward/back). **FadeThroughTransition** is for unrelated destinations such as bottom-navigation tabs.

## Part 5: Custom and designer-made
- **Without `super(repaint: progress)`:** the wave freezes. Nothing rebuilds the widget and nothing tells the painter to
  repaint. Setting `shouldRepaint` to `true` doesn't help because `shouldRepaint` is only asked when a *new painter
  object* arrives through a rebuild, and frames from the controller never go through it.
- **Lottie `fr`, `ip`, `op`:** `success.json`: fr = 30, ip = 0, op = 60 → (60 − 0) / 30 = **2.0 s** = `composition.duration`.
  `like.json`: fr = 30, ip = 0, op = 30 → **1.0 s**. (Check the same for the file you finally use.)
- **Rive can do what Lottie can't:** a state machine reacts to inputs at runtime (bool/number/trigger), so the
  animation can branch and respond to taps/hover/data. Lottie is a fixed timeline you can only play, seek or reverse.
- **CustomPainter vs Lottie:** CustomPainter is tiny (no file), uses theme colours, and can draw from live data
  (charts, progress, audio levels). Lottie is better for complex illustrated motion a designer made.

## Checkpoint questions
1. **One frame of the explicit demo:** screen refresh → engine calls the scheduler → `Ticker` (created by
   `SingleTickerProviderStateMixin` in `_ExplicitDemoState`, explicit_demo.dart) → `AnimationController` (`_controller`,
   explicit_demo.dart) updates its value 0..1 → `CurvedAnimation` (`_turns`, explicit_demo.dart) applies easeInOut →
   `RotationTransition` (created in `build`) listens, rebuilds its own subtree → it builds a `Transform` whose
   `RenderTransform` render object gets the new rotation → paint → the rotated logo on screen.
2. **Implicit vs explicit:** *Implicit:* demo 4 (AnimatedContainer) and demo 1 (TweenAnimationBuilder): a one-off
   change to a target value, no repeat, no coordination. *Explicit:* demo 5/9 (AnimationController, Interval): needs repeat,
   reverse, scrubbing, or several animations on one timeline. Switch to explicit when it must repeat forever, be
   discontinuous, or coordinate several widgets.
3. **Tween vs Curve:** the Tween decides *which values* (begin → end); the Curve decides *how fast* time is mapped on
   them. Tween(100→200) at half time: linear = **150**; `Curves.easeIn` is **smaller** (about 131), because it starts slowly.
4. **Hero** needs the same `tag` on both routes (unique per route). **AnimatedList** needs its `GlobalKey` and
   `insertItem/removeItem` calls matching every change to the data. Missing tag: no flight, the widget just
   appears. Out of sync list: wrong item shown or a range error.
5. **dispose:** a controller owns a Ticker; if the State is disposed while it runs you get "disposed with an active
   Ticker" and a leak. **vsync** ties the ticker to the screen refresh and mutes it when the screen is off, so a
   hidden animation doesn't burn battery or run forever.

## Assets: sources and licences
| File | Source | Licence |
|---|---|---|
| `assets/lottie/success.json` | Hand-written JSON (a scaling circle), generated for this lab | Own work, CC0 / public domain |
| `assets/lottie/like.json` | Hand-written JSON (a pulsing circle), generated for this lab | Own work, CC0 / public domain |
| `assets/rive/…riv` | **TODO: add the community file, its URL and licence here** | |

## Not done / to do by me
- T19: download a free `.riv` from the Rive community into `assets/rive/`, set the three constants at the top of
  `lib/demos/designer_demo.dart`, and fill in the table above.
- T21–T22 (Firebase) and the screen recording: individual / must be done by me.
