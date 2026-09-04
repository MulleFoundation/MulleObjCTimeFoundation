### 0.2.6

* NSDate initWithTimeIntervalSinceReferenceDate: leaks no longer. Previously it
  abandoned the intermediate instance it created
* stress tests use joinable threads (mulleStart/mulleJoin) instead of
  detachNewThreadSelector:, making shutdown deterministic and valgrind-clean
* source headers were updated with uniform license headers; API docs were moved
  from asset/dox/TOC.md to asset/dox/api/toc/index.md

### 0.2.5

Various small improvements
