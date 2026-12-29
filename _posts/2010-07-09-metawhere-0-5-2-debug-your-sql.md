---
comments: true
layout: post
slug: metawhere-0-5-2-debug-your-sql
title: MetaWhere 0.5.2 - Debug your SQL
tags:
- coding
- meta_where
related:
- 2010-05-11-activerecord-relation-vs-arel
- 2010-07-26-metawhere-updates-in-more-detail
---

I just pushed version 0.5.2 of MetaWhere after some [discussion on the Rails core mailing list](http://groups.google.com/group/rubyonrails-core/browse_thread/thread/cd51596294dbd897), adding the debug_sql method. What's the difference between debug_sql and to_sql, you ask?

<!--more-->

While the to_sql method is a handy way to show your query, but [as I've written about before](/2010/05/11/activerecord-relation-vs-arel/#to_sql), it has its shortcomings. When your query is going to eager load some records and has conditions referencing the eager loaded tables, ActiveRecord changes its generated query, but to_sql is none the wiser. Enter debug_sql:

```irb
    ruby-1.9.2-head > Article.includes(:comments).where(:comments => {:body => 'hey'}).to_sql
     => SELECT "articles".* FROM "articles" WHERE ("comments"."body" = 'hey')
    #
    # LIES!!!
    #
    ruby-1.9.2-head > Article.includes(:comments).where(:comments => {:body => 'hey'}).debug_sql
     => SELECT "articles"."id" AS t0_r0, "articles"."title" AS t0_r1,
               "articles"."body" AS t0_r2, "articles"."created_at" AS t0_r3,
               "articles"."updated_at" AS t0_r4, "articles"."lookup_id" AS t0_r5,
               "comments"."id" AS t1_r0, "comments"."article_id" AS t1_r1,
               "comments"."body" AS t1_r2, "comments"."created_at" AS t1_r3,
               "comments"."updated_at" AS t1_r4
        FROM   "articles" LEFT OUTER JOIN "comments"
               ON "comments"."article_id" = "articles"."id"
        WHERE  ("comments"."body" = 'hey')
    # The (ugly) truth!
```
