# Xcode 26 empty-product-name fix

The previous generated project allowed Xcode 26 to resolve PRODUCT_NAME as an empty string. That produced `.app`, `.appex`, and `.swiftmodule` outputs and caused duplicate-output build failures.

This package explicitly pins:

- LexiGlow product, executable, and module names
- LexiGlowWidget product, executable, and module names
- ALWAYS_SEARCH_USER_PATHS = NO

The GitHub workflow now prints these resolved settings before compilation and fails before packaging if the expected named products are not produced.
