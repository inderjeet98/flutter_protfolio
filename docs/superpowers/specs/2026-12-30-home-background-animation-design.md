# Home screen background animation

Date: 2026-12-30. Status: approved in conversation ("run it").

## Why

The home screen has a lot of empty dark space around the headline and the bird card. A moving
background should fill it and show at a glance that this portfolio belongs to someone who builds
mobile apps.

## What the visitor sees

- Faint Flutter code types itself, line by line, in the upper-left of the home screen.
- Some words of the code zoom as they are typed (added later, at the owner's request): the
  names of the parts of the screen being built, such as `ChatScreen` or `MessageBubble`, four
  to six per snippet. A word grows to 1.6 times its size and brightens in 0.2 s, then settles
  back within 0.9 s. Nothing around it moves; zoomed, it is drawn over its neighbours. Code
  that is faint because the headline is over it does not zoom.
- Words of the code also float all over the banner (added later, at the owner's request):
  every name in the code, such as `Scaffold`, `Widget` or `ChatHeader`, about nine a snippet.
  They come in five colours, never the same as the word before, and every third one is bold
  (drawn bold from the regular font, so no second font is fetched). As
  each one is typed it appears somewhere else on the page, a different place each time, with
  every area of the page getting its share. There it keeps growing, to three times its size,
  and from about 2.4 times on it fades out; the whole thing takes 2 s. These words are behind
  everything else and no brighter than the code. On wider screens a word that would pass
  behind the headline, description or button is drawn at 40% of that, so they stay easy to
  read; on mobile widths, where the text is spread down the page, all of them are faint.
- A glowing phone outline sits in the empty area between the headline and the bird card.
- Each time a code block finishes typing, the phone's screen changes, so the code appears to
  become the screen.
- The old screen lifts out of the phone, floats away as a tilted card and fades. The new screen
  rises inside the phone.
- Five drawn app screens take turns: login, chat, dashboard, shop, profile. They are drawn in the
  site's pink and blue glow style. They are not screenshots.
- The loop runs forever, about 6 seconds per screen.

```
  class LoginScreen extends …           ┌────┐  ┌────┐
    Widget build(context) {             │chat│ ↗│shop│  ← screens that left
      return Scaffold(                  └────┘  └────┘    the phone, fading
                                   ╭──────╮
  My Personal Portfolio            │ ▭▭▭  │           ┌────────┐
  Flutter Developer                │ ▭▭   │ ← phone   │  bird  │
  5+ years of experience…          │ ▭▭▭  │           │  card  │
  [ Download Resume ]              ╰──────╯           └────────┘
```

## Goals

- Home screen only.
- Dim enough that the headline, description and buttons stay easy to read.
- Never takes clicks: every button and link on the home screen works as before.
- Works at every window width the site supports, with no layout errors.
- On mobile widths: a smaller, simpler version. The code stays, and the phone becomes a small
  dim phone to the right of the picture.
- Stops when the visitor leaves the home screen and starts again when they return.

## Not doing

- No animation on Projects, Experience, Certifications or About. Those pages are full of cards.
- No real app screenshots in the phone. They are light-coloured and 2–4 MB each, and the
  Projects page already shows them.
- No change to where the headline, buttons or bird card sit.

## Would make it a failure

- The headline or description becomes hard to read.
- The page stutters, or a "overflowed by N pixels" stripe appears at some width.
- The first load gets noticeably heavier.

## Approaches considered

1. **Drawn in Flutter, one clock (picked).** The phone, the screens and the floating cards are
   drawn with Flutter's canvas, and one animation clock drives the code and the phone together.
   No new packages, nothing extra to download, sharp at any size, and the code and the screens
   stay in step. Costs more Dart code than the others.
2. **A Lottie or Rive animation file.** Needs the animation designed in another tool and a new
   package. The typed code could not easily stay in step with the screens.
3. **A video or GIF behind the page.** Simple to place, but a heavy download, blurry on large
   screens, and it cannot change shape for mobile.

The choice of approach was left to Claude; the visitor-facing design above is what was approved.

## Decisions made by Claude (not discussed)

- Code font: JetBrains Mono, loaded through the `google_fonts` package the site already uses.
- The code snippets are short, made-up Flutter widgets named after the screen they produce
  (`LoginScreen`, `ChatScreen`, …).
- Visitors whose device asks for reduced motion get one still frame instead of the loop.
- On mobile widths the small phone sits to the right of the picture, level with it. This
  document first said "bottom-right corner"; that space is only free on tall phones, while the
  space beside the picture is free on every phone.
- On desktop and tablet widths the phone is laid out in the gap of the home screen's row, so it
  is always exactly between the text and the bird card. Floating cards drift up and to the right,
  behind the bird card.

## Left to the builder

- Exact timings, opacities, sizes and the drawing of each screen, within the goals above.
