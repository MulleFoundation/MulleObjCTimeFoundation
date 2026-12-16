## 0.4.0






feature: add NSDate dateWithTimeIntervalSinceNow: and expose isEqualToDate:

* new +[NSDate dateWithTimeIntervalSinceNow:] builds a date offset by a number of seconds from the current time; negative values produce a date in the past
* -[NSDate isEqualToDate:] is now declared in the public header, so it can be called without a forward declaration
* "now plus N seconds" no longer requires manually combining timeIntervalSinceReferenceDate with the reference-date initializer



* Point the README's mulle-sde links at https://mulle-sde.github.io/ instead of the GitHub repo
* Pin the MulleObjC and mulle-objc-tools sourcetree dependencies to the latest-0.30 and latest-0.25 tags

feature: add NSDate dateWithTimeIntervalSinceNow: factory method

* new +[NSDate dateWithTimeIntervalSinceNow:] returns a date relative to now
* -[NSDate isEqualToDate:] is now declared in the public header (it was implemented but previously undeclared)
* added now-and-equal regression test exercising both without local forward declarations


## 0.3.0








* Add class-level `timeIntervalSince1970`, exposing the current time in seconds since 1.1.1970 without creating an ephemeral `NSDate`.
* Document `+[NSDate date]` as returning `instancetype`.


feature: add +[NSDate timeIntervalSince1970]

* new +[NSDate timeIntervalSince1970] class method reads the current time as seconds since 1970, so reading "now" no longer requires allocating an ephemeral NSDate
* +[NSDate date] now returns instancetype and is built on the standard +instance factory instead of alloc/init/autorelease


### 0.2.6



* NSDate initWithTimeIntervalSinceReferenceDate: now releases the intermediate instance it previously abandoned
* stress tests use joinable threads (mulleStart/mulleJoin) instead of detachNewThreadSelector:, making shutdown deterministic and valgrind-clean
