---
comments: true
layout: post
slug: squeel-1-0-released
title: Squeel 1.0 Released!
tags:
- activerecord
- coding
- squeel
related:
- 2011-02-18-the-metawhere-2-0-rewrite
- 2011-09-29-a-belated-post-on-squeel-sifters
- 2012-05-30-sql-literals-in-squeel-or-overriding-backticks-in-ruby
---
I can’t begin to say how long I’ve been looking forward to writing this post. Actually, I guess I can. About a year and 2 months, based on the date of my post about [“The MetaWhere 2.0 Rewrite”][1]. [Squeel][2] has just reached an important milestone in its life: [version 1.0][3]. Since I [initially started working on it][4], it’s evolved in ways I didn’t even imagine.  

<!--more-->

## What’s new since 0.9.5?

* Default scopes are now being maintained when creating new records with AR 3.1/3.2, fixing [issue #113][5].
* Counts with a select containing a non-string value now work properly, fixing (longstanding — sorry!) [issue #83][6].
* Functions and operations can now be ANDed, ORed, and NOTted, allowing for easier combination of boolean operations/functions, and fixing [issue #114][7].
* Added a simple generator for a sample Squeel initializer, in response to the feature request in [issue #104][7].

Thanks so much for all of the bug reports and feature requests!

## So, how did it turn out?

Back when I was [planning the rewrite][8], I promised it would be 4 things:

* **Modern** – Releases, bundling, running the specs — pretty much everything is much less hassle than before. Environment variables allow for easy testing against varying versions of Rails/ARel, and a rake console task makes it easy to play around with Squeel using test data from the Git repo before committing to using it in your application.
* **Well-tested** – 777 examples, 0 failures. Even if you take into account some of the programmatically generated specs covering each predicate type for nodes that support them, there’s still a ton of testing here, helping to protect against regressions.
* **Modular** – According to cloc, Squeel’s lib directory is 2,129 lines of code spread across 30 files. Splitting ORM support out into adapters has enabled seamless support of ActiveRecord versions from 3.0 – 3.2, despite some significant differences in the underlying functionality. Additionally, during development, code supporting polymorphic belongs_to joins was factored into its own standalone gem, [Polyamorous][9].
* **Powerful** – I’ve made a ton of different posts about the powerful functionality exposed by Squeel before, but I’ll outline a few nifty things below. Hopefully, I’ll convince you to give Squeel a try, if you haven’t already.

## Yo dawg, I heard you like features...

...so I put a feature list in Squeel’s post so it can feature its features.

### Block-based DSL

Squeel queries are expressed in a block (instance_evaled by default, but [customizable][10]), allowing lots of fun syntactic sugar without monkeypatching Symbol to do it. This includes SQL operators that look like Ruby operators, SQL function calls that look just like Ruby method calls, and more.

```ruby
Article.where{id + 1 == 2}
=> [#<Article id: 1, title: "...">]
 
Article.select{[id,lower(title).as(title)]}.to_sql
=> SELECT "articles"."id", lower("articles"."title") AS title FROM "articles"
 
Article.select{[id,lower(title).as(title)]}.first
=> #<Article id: 1, title: "soluta consequatur consequatur non a necessitatibus..."> 
 
Article.group{person_id}.having{id == max(id)}.to_sql
=> SELECT "articles".* FROM "articles"  GROUP BY "articles"."person_id"
   HAVING "articles"."id" = max("articles"."id")
```

### KeyPaths

Referring to associations in queries is a pain with nested hashes. KeyPaths let you drill down several levels at once:

```ruby
Person.joins{articles.comments}.
       where{articles.comments.body =~ '%blah%'}.to_sql
=> "SELECT "people".* FROM "people" 
   INNER JOIN "articles" ON "articles"."person_id" = "people"."id" 
   INNER JOIN "comments" ON "comments"."article_id" = "articles"."id" 
   WHERE "comments"."body" LIKE '%blah%'"
```

### Sifters

Sifters are sort of like scopes, but more flexible. They’re basically little snippets of conditions that take parameters. This lets them be used successfully to search against joined associations, where a named scope might fail.

For example, let’s say you want to search your articles by title or body containing a string (for the sake of argument let’s say you don’t actually care about how non-performant such a query will be). So you write a scope that looks like this (using Squeel’s “|” operator for the OR, of course):

```ruby
def self.title_or_body_contains(string)
  where{title.matches("%#{string}%") | body.matches("%#{string}%")}
end
```

That works great, but because only scopes defined on the base model are available, it breaks when you want to use those conditions in a query for all people who wrote articles that contain the string. So you convert it to a sifter:

```ruby
class Article < ActiveRecord::Base
  sifter :title_or_body_contains do |string|
    title.matches("%#{string}%") | body.matches("%#{string}%")
  end
end

# OR...

def self.title_or_body_contains(string)
  # AR::Base.squeel creates a Squeel DSL block that is "unattached" to
  # where_values, select_values, etc.
  squeel{title.matches("%#{string}%") | body.matches("%#{string}%")}
end
```

Now you can write:

```ruby
Article.where{sift :title_or_body_contains, 'awesome'}
=> SELECT "articles".* FROM "articles"  
   WHERE ((
     "articles"."title" LIKE '%awesome%' 
     OR "articles"."body" LIKE '%awesome%'
   ))

Person.joins{articles}.
       where{articles.sift(:title_or_body_contains, 'awesome')}
# => SELECT "people".* FROM "people" 
     INNER JOIN "articles" ON "articles"."person_id" = "people"."id" 
     WHERE ((
       "articles"."title" LIKE '%awesome%' 
       OR "articles"."body" LIKE '%awesome%'
     ))
```

### Lazy evaluation of association conditions

This basically means that you can join associations to your heart’s content, without worrying about what aliases are assigned to them when constructing the query. This is handiest when you’re dealing with self-referencing associations like a Person who has_many :children and belongs_to :parent, all in the people table.

Here’s a nonsensical example, traversing back and forth across the associations:

```ruby
Person.joins{children.parent.children}.
       where{
         (children.name.like 'Ernie%') |
         (children.parent.name.like 'Ernie%') |
         (children.parent.children.name.like 'Ernie%')
       }
=> SELECT "people".* FROM "people" 
   INNER JOIN "people" "children_people" ON "children_people"."parent_id" = "people"."id" 
   INNER JOIN "people" "parents_people" ON "parents_people"."id" = "children_people"."parent_id" 
   INNER JOIN "people" "children_people_2" ON "children_people_2"."parent_id" = "parents_people"."id" 
   WHERE ((("children_people"."name" LIKE 'Ernie%' 
         OR "parents_people"."name" LIKE 'Ernie%') 
         OR "children_people_2"."name" LIKE 'Ernie%'))
```

### Columns as Values

This one was [subject of some debate][11], but observing a few simple, common-sense guidelines gives you a way to refer to columns in the value-side of conditions that wasn’t previously available.

For instance, here’s a query that finds all children with the same name as their parent — note the tilde (~), which anchors the right-hand side of the comparison to the base model, instead of using the left-hand side’s nesting:

```ruby
Person.joins{children}.where{children.name == ~name}.to_sql
=> SELECT "people".* FROM "people" 
   INNER JOIN "people" "children_people" ON "children_people"."parent_id" = "people"."id" 
   WHERE "children_people"."name" = "people"."name""
```

### SQL Literals

Finally, in the unlikely event that you still can’t get what you’re looking for using Squeel, the DSL has a convenient escape to raw SQL via backticks (`):

```ruby
Article.select{[id, `"WACKY STUFF HERE"`.as('title')]}.first
=> #<Article id: 1, title: "WACKY STUFF HERE">
```

Obviously, when you’re dealing with raw SQL, escaping any user-supplied input is your own job, so if you intend to provide user-supplied input to your raw SQL, **please ensure you know what you’re doing. :)** Still, a useful trick to have up your sleeve!

## That’s it, for now!

I’m really excited to hit this milestone. If you haven’t given Squeel a try yet, because you were waiting on it to mature, now’s the time. Please give it a try and let me know what you think, and what you’d like to see next! Thanks!

 [1]: /2011/02/18/the-metawhere-2-0-rewrite/ "The MetaWhere 2.0 Rewrite"
 [2]: https://github.com/ernie/squeel/ "Squeel on GitHub"
 [3]: https://github.com/ernie/squeel/commit/ff85468ff6698f1415d4441769bea37756d5bd34 "Version 1.0.0 commit"
 [4]: https://github.com/ernie/meta_where/commit/fa14f343c41ab6f78345213e0638ecefd8affe56 "Rewrite commit on MetaWhere"
 [5]: https://github.com/ernie/squeel/issues/113
 [6]: https://github.com/ernie/squeel/issues/83
 [7]: https://github.com/ernie/squeel/issues/114
 [8]: /2011/02/18/the-metawhere-2-0-rewrite/
 [9]: https://github.com/ernie/polyamorous "Polyamorous on GitHub"
 [10]: https://github.com/ernie/squeel/wiki/Common-issues#wiki-instance_eval
 [11]: https://github.com/ernie/squeel/issues/67  
