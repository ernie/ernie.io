---
comments: true
layout: post
title: 7 Lines Every Gem's Rakefile Should Have
tags:
- coding
related:
- 2011-10-18-you-should-write-a-ruby-gem
- 2011-01-25-how-writing-libraries-restored-my-faith-in-open-source
---
Having ample documentation and solid test coverage for your gem is great. But
nothing beats dropping into a console and just playing around.

Make it easy on yourself, and easy on your users. Add these 7 lines to your
project's Rakefile:

```ruby
task :console do
  require 'irb'
  require 'irb/completion'
  require 'my_gem' # You know what to do.
  ARGV.clear
  IRB.start
end
```

Now, a suitable playground is only a `rake console` away. For bonus points, if
your gem requires a bit of fixture data to do anything useful, you can stage
some data before starting the console. Even users who aren't adept at writing
tests should be able to give you steps to reproduce problems using this
console, in a clean environment free of their app code and other gems.
