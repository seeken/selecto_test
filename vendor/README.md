# vendor/

Deploy-time copies of the private Selecto repos (`selecto_api`, `selecto_views`).
Everything here except this file is git-ignored.

Before `fly deploy`, run:

    scripts/vendor_private_deps.sh

It copies the commits pinned in `mix.lock` from the sibling checkouts
(`../selecto_api`, `../selecto_views`, or `SELECTO_LIVE_SELECTO_API` /
`SELECTO_LIVE_SELECTO_VIEWS`) into this directory and writes `COMMITS`. The
Dockerfile builds against these copies, so the Fly builder needs no GitHub
credentials. Rerun it whenever those pins change.
