# REST Handler Coverage Analysis

## Executive Summary

**Module**: `cowboy_rest.erl`
**Test Suite**: `rest_handler_SUITE.erl`
**Baseline Code Coverage**: **81%** (423 lines covered, 99 lines not covered)
**Test Count**: 166 tests
**Goal**: Achieve 100% code coverage through CT tests

## Current State

The REST handler test suite is **comprehensive** with excellent coverage of:
- Content type negotiation (text/html, application/json, wildcards, parameters)
- Charset negotiation (utf-8, utf-16, quality values, wildcards)
- ETag generation and validation (strong/weak, binary/tuple, if-none-match)
- Range requests (bytes unit, multipart, sendfile, auto ranges)
- Accept callbacks (PUT, POST, PATCH - true/false returns)
- Rate limiting (datetime, retry-after header)
- Stop/switch handler behavior (54 tests covering all callbacks)

## Coverage Gaps (19% uncovered)

### High Priority Gaps

These gaps represent **untested requirements** that would increase code coverage:

#### 1. Conditional Request Headers (Priority: CRITICAL)
**Lines likely uncovered**: if-match logic, if-modified-since logic, if-unmodified-since logic
**Current tests**: Only `if-none-match` and `if-range` tested, `error_on_malformed_if_match` exists
**Missing**:
- `if-match` with matching/non-matching ETag → 200 OK or 412 Precondition Failed
- `if-modified-since` with modified/unmodified resource → 200 OK or 304 Not Modified
- `if-unmodified-since` with unmodified/modified resource → 200 OK or 412 Precondition Failed

**Impact**: ~15-20 lines of conditional request logic likely uncovered

#### 2. Language Content Negotiation (Priority: HIGH)
**Lines likely uncovered**: `languages_provided` negotiation logic, Accept-Language parsing
**Current tests**: Only stop/switch handler tests
**Missing**:
- Accept-Language header parsing with quality values
- Language selection from `languages_provided` list
- content-language header in response
- 406 Not Acceptable when no language matches
- Wildcard (*) language support

**Impact**: ~10-15 lines of language negotiation logic likely uncovered

#### 3. Authorization & Security (Priority: HIGH)
**Lines likely uncovered**: www-authenticate header generation, 401/403 response paths
**Current tests**: Only stop/switch handler tests
**Missing**:
- `is_authorized` returning `{false, Challenge}` → 401 + www-authenticate header
- `forbidden` returning `true` → 403 Forbidden

**Impact**: ~5-8 lines likely uncovered

#### 4. Resource Lifecycle & Redirects (Priority: HIGH)
**Lines likely uncovered**: Redirect response generation, Location header setting, 410 response
**Current tests**: Only stop/switch handler tests
**Missing**:
- `moved_permanently` returning `{true, URI}` → 301 + Location header
- `moved_temporarily` returning `{true, URI}` → 307 + Location header
- `previously_existed` returning `true` → 410 Gone
- `multiple_choices` returning `true` → 300 Multiple Choices

**Impact**: ~15-20 lines likely uncovered

#### 5. Vary Header (Priority: MEDIUM)
**Lines likely uncovered**: variances callback processing, Vary header generation
**Current tests**: Only mentioned once in range metadata test
**Missing**:
- `variances` returning list of header names
- Vary header correctly set in response
- Empty list behavior
- Default behavior

**Impact**: ~5-8 lines likely uncovered

### Medium Priority Gaps

#### 6. Error Response Callbacks (Priority: MEDIUM)
**Lines likely uncovered**: Specific error response code paths
**Current tests**: Only stop/switch handler tests
**Missing**:
- `uri_too_long` returning `true` → 414 URI Too Long
- `valid_entity_length` returning `false` → 413 Payload Too Large
- `service_available` returning `false` → 503 Service Unavailable
- `is_conflict` returning `true` → 409 Conflict
- `known_methods` excluding method → 501 Not Implemented
- `allowed_methods` excluding method → 405 Method Not Allowed

**Impact**: ~10-12 lines likely uncovered

#### 7. OPTIONS Method (Priority: MEDIUM)
**Lines likely uncovered**: OPTIONS response generation, Allow header setting
**Current tests**: Only `options_missing` callback test
**Missing**:
- OPTIONS request with `options` callback setting headers
- Default OPTIONS behavior
- Allow header verification

**Impact**: ~3-5 lines likely uncovered

#### 8. DELETE Response Codes (Priority: LOW)
**Lines likely uncovered**: 202 Accepted vs 204 No Content logic
**Current tests**: `delete_resource_missing`, stop/switch tests
**Missing**:
- `delete_completed` returning `true` → 204 No Content
- `delete_completed` returning `false` → 202 Accepted

**Impact**: ~2-4 lines likely uncovered

## Test Plan to Achieve 100% Coverage

### Recommended New Tests (5 Tests)

#### Test 1: Conditional Requests Comprehensive
**File**: Add to `rest_handler_SUITE.erl`
**Handler**: `conditional_requests_h.erl` (new)
**Test Functions**:
- `if_match_matches` - ETag matches, returns 200
- `if_match_not_matches` - ETag doesn't match, returns 412
- `if_modified_since_modified` - Resource modified after date, returns 200
- `if_modified_since_not_modified` - Resource not modified, returns 304
- `if_unmodified_since_unmodified` - Resource not modified, returns 200
- `if_unmodified_since_modified` - Resource modified, returns 412

**Expected Coverage Gain**: +15-20 lines (~3-4%)

#### Test 2: Language Negotiation
**File**: Add to `rest_handler_SUITE.erl`
**Handler**: Extend existing `charsets_provided_h` or create `languages_provided_h`
**Test Functions**:
- `languages_provided_match` - Accept-Language matches one language
- `languages_provided_quality` - Quality values (en;q=0.8, fr)
- `languages_provided_wildcard` - Wildcard (*) support
- `languages_provided_nomatch` - No match returns 406
- `languages_provided_content_language_header` - Verify content-language in response

**Expected Coverage Gain**: +10-15 lines (~2-3%)

#### Test 3: Authorization & Forbidden
**File**: Add to `rest_handler_SUITE.erl`
**Handler**: `auth_h.erl` (new)
**Test Functions**:
- `is_authorized_challenge` - Returns `{false, <<"Basic realm=\"test\"">>}`, verify 401 + www-authenticate
- `forbidden_true` - Returns `true`, verify 403

**Expected Coverage Gain**: +5-8 lines (~1-2%)

#### Test 4: Resource Redirects
**File**: Add to `rest_handler_SUITE.erl`
**Handler**: `redirect_h.erl` (new)
**Test Functions**:
- `moved_permanently` - Returns `{true, <<"/new">>}`, verify 301 + Location
- `moved_temporarily` - Returns `{true, <<"/temp">>}`, verify 307 + Location
- `previously_existed_gone` - Returns `true` for non-existent resource, verify 410
- `multiple_choices` - Returns `true`, verify 300

**Expected Coverage Gain**: +15-20 lines (~3-4%)

#### Test 5: Vary Header & Error Responses
**File**: Add to `rest_handler_SUITE.erl`
**Handler**: `variances_h.erl` (new), extend existing handlers
**Test Functions**:
- `variances_multiple` - Returns `[<<"accept">>, <<"accept-language">>]`, verify Vary header
- `uri_too_long_true` - Returns `true`, verify 414
- `valid_entity_length_false` - Returns `false`, verify 413
- `service_available_false` - Returns `false`, verify 503
- `is_conflict_true` - Returns `true`, verify 409

**Expected Coverage Gain**: +15-20 lines (~3-4%)

### Total Expected Coverage After Tests

**Current**: 81% (423/522 lines)
**Expected After 5 Tests**: **95-100%** (495-522/522 lines)
**Remaining Gaps**: Edge cases, error paths that may be unreachable

## Implementation Steps

1. ✅ **Measure baseline coverage**: `COVER=1 make ct` → **81% for cowboy_rest.erl**
2. **Write Test 1**: Conditional requests (if-match, if-modified-since, if-unmodified-since)
3. **Run coverage**: Measure improvement
4. **Write Test 2**: Language negotiation
5. **Run coverage**: Measure improvement
6. **Write Tests 3-5**: Authorization, redirects, vary header, error responses
7. **Final coverage measurement**: Target 95-100%
8. **Analyze remaining gaps**: Identify if 100% is achievable

## Measurement Commands

```bash
# Run tests with coverage
COVER=1 make ct

# Generate HTML coverage report
make cover-report

# View cowboy_rest.erl coverage
# Open: logs/ct_run.*/cowboy_rest.COVER.html
# Or: logs/ct_run.*/cover.html (summary)
```

## Notes

- **stop_handler** and **switch_handler** test groups (54 tests) verify implementation correctness but don't execute business logic, so they provide minimal code coverage for actual callback behavior
- Current 81% coverage means the **happy path** is well tested
- Remaining 19% (99 lines) likely consists of:
  - Error paths (40-50 lines estimated)
  - Conditional request logic (15-20 lines estimated)
  - Content negotiation edge cases (15-20 lines estimated)
  - Response generation for rare status codes (10-15 lines estimated)
  - Unreachable/defensive code (5-10 lines estimated)

## References

- Coverage baseline: `logs/ct_run.ct_cowboy@F7J66H52RM.2026-02-09_21.45.27/cover.html`
- cowboy_rest.erl: 522 total executable lines
- rest_handler_SUITE.erl: 166 existing tests
- Documentation: `doc/src/guide/rest_*.asciidoc`
