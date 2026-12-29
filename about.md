---
layout: page
title: About
description: "I started coding at 6 because I wanted to make video games. Decades later, I make them, and I help engineers see they’re bigger than their code."
---
I started coding when I was 6, because I wanted to make video games. That was <span data-since="1983-08-29">43</span> years ago. These days, I'm building [a mod that turns you into a horrible goose](https://gander.ernie.io) and maintaining [an entire VR-focused ecosystem around Quake III Arena](https://trinity.run), and having a great time doing both. But I spend the bulk of my time on something more worthwhile: People Empowerment (currently, at [Gusto](https://gusto.com)).

What's People Empowerment? Put simply: it's helping people do the best work of their careers. For as long as I've had a [Manager README]({% post_url 2021-08-04-reclaiming-the-manager-readme %}), it's said something like this:

> As a People Empowerer, my purpose is to help you do the best work of your career.
>
> As a person, my purpose is to love you.
>
> Everything I do here is driven by integrating these two purposes.
{: .purpose}

How does that show up in practice?

I once coached someone _off_ my team, because what he liked least about software development was everything that comes with a larger team. He wanted to build things on his own, and development was a team sport where we were.

Another time, I encouraged an early career engineer to ignore her impulse to tick off boxes for performance reviews. Instead, I asked her to focus on her dreams, and trust that growing toward them would result in strong performance reviews _as a side effect_. Later, when I was no longer her manager, she asked if I could make time to go over her next self-review with her. Not to tweak it. She just wanted to celebrate with someone, promotion or not.

She got the promotion.

I never stopped writing software, but somewhere along the way my focus shifted to helping other people write it, and I've [given a bunch of talks](/talks/) about both. After around <span data-since="1997-01-01" data-nearest="5">30</span> years of working in tech, I've seen my fair share of pendulum swings, and the latest one is AI.

This one doesn't scare me, but I see plenty of engineers who feel threatened by it, especially early in their careers. Many of us got stuck in a place where our whole identity was tied up in crafting artisanal bits. If you believe your value is in the code you type, then of course something that types faster than you is going to feel like a threat. But I got into this because I wanted to make stuff, and typing just happened to be how you did it.

So I write here about People Empowerment, and about what it means to build in the age of AI. They're more related than they might sound, because both roads lead me to make the same request: **stop thinking so little of yourself.**

I live in Naples, Florida. I work remotely from here, because I've [long believed]({% post_url 2012-12-15-why-i-love-being-a-programmer-in-louisville-or-why-i-wont-relocate-to-work-for-your-startup %}) that I can do the best work of my career from anywhere, and so can you.

Want to get in touch? <a href="&#109;&#97;i&#108;to&#58;%65rni&#101;&#64;%6&#53;r%6E&#105;e&#46;%6&#57;%6F">E-mail me</a>, or find me [on X](https://x.com/erniemiller).

<script>
  document.querySelectorAll('[data-since]').forEach((span) => {
    const [year, month, day] = span.dataset.since.split('-').map(Number);
    const nearest = Number(span.dataset.nearest || 1);
    const now = new Date();
    const early = now < new Date(now.getFullYear(), month - 1, day);
    const years = now.getFullYear() - year - (early ? 1 : 0);
    span.textContent = Math.round(years / nearest) * nearest;
  });
</script>
