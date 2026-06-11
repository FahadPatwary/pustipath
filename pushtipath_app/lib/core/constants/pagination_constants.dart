/// Pagination configuration constants for the application.
///
/// These constants define the default pagination behavior across all
/// paginated lists in the application (academy content, community posts, etc.).
library;

/// The number of items to load per page.
///
/// This value is used across all paginated lists to maintain consistent
/// pagination behavior. A page size of 20 provides a good balance between
/// reducing the number of network requests and avoiding loading too much
/// data at once.
const int PAGE_SIZE = 20;

/// The initial page number for pagination.
///
/// Pagination starts at page 0 (zero-indexed). This is used as the starting
/// point when loading the first page of data in any paginated list.
const int INITIAL_PAGE = 0;
