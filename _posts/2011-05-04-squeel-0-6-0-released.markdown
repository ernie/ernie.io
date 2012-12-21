---
comments: true
date: 2011-05-04 11:39:35
layout: post
slug: squeel-0-6-0-released
title: Squeel 0.6.0 released
wordpress_id: 868
categories:
- Blog
tags:
- gem
- rails
- squeel
---

I've been hard at work trying to finish up [Squeel](http://erniemiller.org/projects/squeel) before RailsConf (if you're going, and you'd like to meet up, feel free to [stalk me](http://en.oreilly.com/rails2011/profile/111648)). Here's what's new since my last post:




  
  * Most importantly, a reasonably-complete README.

  
  * More documentation sprinkled throughout the code.

  
  * includes, eager_load, preload, reorder, and group can take Squeel DSL blocks now.

  
  * Backported compatibility to Rails 3.0, no longer edge-only!

  
  * Greater consistency in stub/keypath behaviors.

  
  * Added a ["my"](https://github.com/ernie/squeel/commit/9b1efe4b1c35338e0f250cbc8b4d5d0a5ed1bfd0) method to Squeel DSL, for getting access to instance variables and methods from instance_eval's clobbered closure.

  
  * Handling AR::Base objects in a backward-compatible way with stock ActiveRecord (convert to ids)



I feel that Squeel is a huge improvement over MetaWhere. I hope you'll agree, and I hope you'll help by letting me know if there are still any rough edges to iron out, as you migrate your apps!
