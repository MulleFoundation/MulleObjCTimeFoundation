## 0.3.0








* Add class-level `timeIntervalSince1970`, exposing the current time in seconds since 1.1.1970 without creating an ephemeral `NSDate`.
* Document `+[NSDate date]` as returning `instancetype`.


feature: add +[NSDate timeIntervalSince1970]

* new +[NSDate timeIntervalSince1970] class method reads the current time as seconds since 1970, so reading "now" no longer requires allocating an ephemeral NSDate
* +[NSDate date] now returns instancetype and is built on the standard +instance factory instead of alloc/init/autorelease


### 0.2.6



* NSDate initWithTimeIntervalSinceReferenceDate: now releases the intermediate instance it previously abandoned
* stress tests use joinable threads (mulleStart/mulleJoin) instead of detachNewThreadSelector:, making shutdown deterministic and valgrind-clean
