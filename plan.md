# Pure Lua 5.4 TOML 1.0.0 Library - Implementation Plan

## Project Overview

**Goal**: Create a production-ready TOML 1.0.0 read/write library in pure Lua 5.4

**Status**: 🚧 In Progress

**Timeline**: 6 weeks

---

## Architecture Decisions

### Core Design Choices

| Aspect | Choice | Rationale |
|--------|--------|-----------|
| **Parser Architecture** | Hand-written recursive descent | No external dependencies (LPeg requires C compilation), better error messages |
| **Test Framework** | Busted | Most active Lua testing framework, BDD-style |
| **Data Representation** | Native Lua tables | Natural mapping, easy to use |
| **File Organization** | Many small files (200-400 lines each) | High cohesion, low coupling |
| **Error Handling** | Rich error objects with line/column numbers | Excellent debugging experience |

### Module Structure

```
toml.lua/
├── src/
│   ├── toml.lua                   # Main entry point
│   ├── toml/
│   │   ├── lexer.lua              # Tokenizer/scanner
│   │   ├── parser.lua             # Main parser coordinator
│   │   ├── serializer.lua         # TOML encoder
│   │   ├── datetime.lua           # Datetime parsing/encoding
│   │   ├── error.lua              # Error handling utilities
│   │   ├── parser/                # Parser components
│   │   │   ├── values.lua         # Value parsers (string, number, etc.)
│   │   │   ├── tables.lua         # Table key-value parser
│   │   │   ├── arrays.lua         # Array parser
│   │   │   └── headers.lua        # Header parsers ([section])
│   │   └── serializer/            # Serializer components
│   │       ├── values.lua         # Value serializers
│   │       ├── tables.lua         # Table serialization
│   │       └── arrays.lua         # Array serialization
├── spec/                          # Test suite (Busted)
│   ├── toml_spec.lua              # Main test suite
│   ├── lexer_spec.lua             # Lexer tests
│   ├── parser_spec.lua            # Parser tests
│   ├── serializer_spec.lua        # Serializer tests
│   └── fixtures/                  # Test fixtures
│       ├── valid/                 # Valid TOML files
│       └── invalid/               # Invalid TOML files
├── examples/
│   ├── basic.lua                  # Basic usage examples
│   └── advanced.lua               # Advanced features
├── README.md
├── plan.md                        # This file
└── rockspec.toml                  # LuaRocks package spec
```

### API Design

```lua
local toml = require("toml")

-- Parsing
local data = toml.parse(string)          -- Parse TOML string
local data = toml.parse_file(path)       -- Parse TOML file

-- Serialization
local string = toml.encode(data)         -- Encode to TOML string
local ok, err = toml.encode_file(data, path)  -- Encode to file

-- Utilities
local is_valid = toml.validate(data)     -- Validate parsed data
```

### TOML 1.0.0 Data Types Support

| Type | Status | Notes |
|------|--------|-------|
| Basic Strings | ✅ Done | Escape sequences, Unicode |
| Multi-line Basic Strings | ✅ Done | Line ending backslash |
| Literal Strings | ✅ Done | No escaping |
| Multi-line Literal Strings | ✅ Done | Raw content |
| Integers | ✅ Done | Decimal, hex, octal, binary, underscores |
| Floats | ✅ Done | Fractional, exponent, inf, nan |
| Booleans | ✅ Done | true, false |
| Offset Date-Time | ⬜ Not started | RFC 3339 with offset |
| Local Date-Time | ⬜ Not started | RFC 3339 without offset |
| Local Date | ⬜ Not started | Date only |
| Local Time | ⬜ Not started | Time only |
| Arrays | ✅ Done | Nested, mixed types |
| Tables | ✅ Done | [header], dotted keys |
| Inline Tables | ✅ Done | {key = value} |
| Array of Tables | ✅ Done | [[header]] |

---

## Implementation Phases

### Phase 1: Foundation ✅ Completed

**Goals**:
- Set up project structure
- Implement lexer
- Basic test infrastructure

**Tasks**:
- [x] Initialize repository structure
- [x] Set up Busted testing framework
- [x] Implement error handling utilities (`error.lua`)
- [x] Implement lexer (`lexer.lua`)
- [x] Add comprehensive lexer tests
- [x] Create test fixtures

**Deliverables**:
- Working lexer with full token type support
- Test infrastructure running
- Error reporting framework

**Status**: ✅ All tests passing (26 tests)

**Risk**: Low - lexer is well-defined, testable independently

---

### Phase 2: Core Parsing ✅ Completed

**Goals**: Parse basic TOML documents

**Tasks**:
- [x] Implement AST node definitions (`ast.lua`)
- [x] Create parser coordinator (`parser.lua`)
- [x] Implement key-value parsing
- [x] Implement basic value parsers:
  - [x] String parser
  - [x] Number parser (integer)
  - [x] Boolean parser
- [x] Implement table header parsing `[section]`
- [x] Add parser tests
- [x] Create main toml.lua module

**Deliverables**:
- Parse simple key-value pairs
- Parse basic tables
- Roundtrip simple documents

**Status**: ✅ All tests passing (64 tests total)

**Risk**: Medium - grammar complexity, edge cases in values

---

### Phase 3: Advanced Parsing 🚧 In Progress

**Goals**: Complete parser implementation

**Tasks**:
- [x] Implement float parsing (with exponent notation)
- [x] Implement array parsing (nested, multi-line)
- [x] Implement inline tables `{key = value}`
- [x] Implement array of tables `[[items]]`
- [ ] Implement dotted key syntax `parent.child.key`
- [ ] Handle datetime parsing (all 4 types)
- [ ] Duplicate key detection
- [ ] Pass toml-test valid suite

**Deliverables**:
- Full TOML 1.0 parsing support
- Proper error messages for invalid inputs

**Risk**: High - complex nesting, datetime parsing, edge cases

---

### Phase 4: Serialization ⬜ Not Started

**Goals**: Implement TOML encoder

**Tasks**:
- [ ] Create serializer architecture (`serializer.lua`)
- [ ] Implement value serializers
- [ ] Implement table serialization (inline vs multi-line)
- [ ] Implement array serialization
- [ ] Handle datetime formatting
- [ ] Add formatting options (indent, sort keys)
- [ ] Add serializer tests

**Deliverables**:
- Full encoding support
- Pretty-printing options
- Roundtrip correctness

**Risk**: Medium - formatting decisions, ambiguous representations

---

### Phase 5: Polish & Optimization ⬜ Not Started

**Goals**: Production-ready library

**Tasks**:
- [ ] Performance optimization (profiling)
- [ ] Comprehensive error messages
- [ ] Documentation (README, API docs, examples)
- [ ] Additional edge case handling
- [ ] Achieve 80%+ test coverage
- [ ] Lua 5.4 specific optimizations

**Deliverables**:
- 80%+ test coverage
- Full documentation
- Performance benchmarks

**Risk**: Low - incremental improvements

---

### Phase 6: Release ⬜ Not Started

**Goals**: Public release

**Tasks**:
- [ ] Final testing across platforms
- [ ] Create LuaRocks rockspec
- [ ] Write release notes
- [ ] Publish to LuaRocks
- [ ] Create GitHub release

**Deliverables**:
- v1.0.0 release
- Published on LuaRocks

**Risk**: Low - final validation

---

## Risk Assessment

### Technical Risks

| Risk | Probability | Impact | Mitigation |
|------|------------|--------|------------|
| Datetime parsing complexity | Medium | High | Use RFC 3339 patterns, extensive test fixtures |
| Table key ordering determinism | Low | Medium | Use sorted keys option, test extensively |
| String escape sequences | Medium | Medium | Reference TOML spec examples, unit tests |
| Ambiguous representations | Medium | Medium | Document serialization choices, offer options |
| Performance on large files | Low | Low | Profile in Phase 5, optimize hot paths |

---

## Quality Checklist

### Code Quality (per coding standards)
- [ ] Functions < 50 lines
- [ ] Files < 800 lines
- [ ] No deep nesting (>4 levels)
- [ ] Proper error handling at all levels
- [ ] No hardcoded values
- [ ] No mutation (immutable patterns)
- [ ] 80%+ test coverage

### Pre-commit Checklist
- [ ] All tests pass (`busted`)
- [ ] Coverage target met (`luacov`)
- [ ] Documentation updated
- [ ] Examples tested
- [ ] toml-test conformance verified

---

## Dependencies

**Runtime**: None (pure Lua 5.4)

**Development**:
- `busted` - Testing framework
- `luacov` - Code coverage
- `toml-test` - Conformance test suite

---

## Progress Tracking

### Phase Status

- Phase 1: Foundation - ✅ Completed (100%)
- Phase 2: Core Parsing - ✅ Completed (100%)
- Phase 3: Advanced Parsing - 🚧 In Progress (80%)
- Phase 4: Serialization - ⬜ Not Started (0%)
- Phase 5: Polish & Optimization - ⬜ Not Started (0%)
- Phase 6: Release - ⬜ Not Started (0%)

### Overall Progress: 45%

### Test Coverage
- **Total Tests**: 64 passing
- **Test Files**: 6 files
- **Coverage Areas**:
  - Error handling: 7 tests
  - Lexer: 23 tests
  - AST: 12 tests
  - Parser: 14 tests
  - Main module: 17 tests

### Completed Components
- ✅ `src/toml/error.lua` - Error handling utilities
- ✅ `src/toml/lexer.lua` - Tokenizer/scanner
- ✅ `src/toml/ast.lua` - AST node definitions
- ✅ `src/toml/parser.lua` - Recursive descent parser
- ✅ `src/toml.lua` - Main module with parse API

### Remaining Components
- ⬜ `src/toml/datetime.lua` - Datetime parsing
- ⬜ `src/toml/serializer.lua` - TOML encoder
- ⬜ Documentation (README, examples)
- ⬜ LuaRocks package

---

## References

- [TOML v1.0.0 Specification](https://toml.io/en/v1.0.0)
- [toml-test - Language agnostic test suite](https://github.com/toml-lang/toml-test)
- [Busted - Elegant Lua unit testing](https://github.com/lunarmodules/busted)
- [Lua 5.4 Reference Manual](https://www.lua.org/manual/5.4/manual.html)

---

*Last Updated: 2026-04-24*
