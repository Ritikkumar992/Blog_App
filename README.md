# blog_app

A new Flutter project.

## Getting Started

This project is a starting point for a Flutter application.

A few resources to get you started if this is your first Flutter project:

- [Lab: Write your first Flutter app](https://docs.flutter.dev/get-started/codelab)
- [Cookbook: Useful Flutter samples](https://docs.flutter.dev/cookbook)

For help getting started with Flutter development, view the
[online documentation](https://docs.flutter.dev/), which offers tutorials,
samples, guidance on mobile development, and a full API reference.


┌──────────────────────────┐
│        UI (Widget)       │
│  BlogPage / BlogCard UI  │
└─────────────┬────────────┘
    add(BlogFetchAllBlogs)
┌──────────────────────────┐
│        BLoC Layer        │
│        BlogBloc          │
│                          │
│  Event → BlogFetchAll    │
│  State → BlogLoading     │
└─────────────┬────────────┘ 
            calls
┌──────────────────────────┐
│       Use Case Layer     │
│       GetAllBlogs        │
│  (Single business rule)  │
└─────────────┬────────────┘ 
        delegates
┌──────────────────────────┐
│    Repository Layer      │
│   BlogRepositoryImpl     │
│                          │
│  - Decide data source    │
│  - Merge data            │
│  - Handle offline        │
└──────────────────────────┘
    ┌────────┴─────────┐
    ▼                  ▼
┌───────────────┐   ┌────────────────┐
│ Local DataSrc │   │ Connection     │
│ (DB / Cache)  │   │ Checker        │
└───────┬───────┘   └───────┬────────┘ 
      online              offline
┌────────────────┐     return local
│ Remote Sources │
│  - API DS      │
│  - Remote DS   │
└───────┬────────┘ 
    HTTP Call
┌──────────────────────────┐
│      API Service         │
│   (http.get / parsing)   │
└─────────────┬────────────┘
    Response (JSON → Model)
┌──────────────────────────┐
│    Repository Layer      │
│  - Merge all data        │
│  - Save to local cache   │
│  - Return Either         │
└─────────────┬────────────┘
    Either<Failure, Data>
┌──────────────────────────┐
│         BLoC Layer       │
│                          │
│  Success → BlogsDisplay  │
│  Failure → BlogFailure   │
└─────────────┬────────────┘
        State emitted
┌──────────────────────────┐
│        UI (Widget)       │
│                          │
│ Loader / Error / ListUI  │
└─────────────┴────────────┘
            🔁
        (Cycle Repeats)

