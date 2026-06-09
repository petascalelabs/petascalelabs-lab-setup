# petascalelabs-lab-setup

Lab environments for the courses on [petascalelabs](https://petascalelabs.com) /
`data-learning`. This repo holds **only the *how to run***: Dockerfiles,
`docker-compose.yml`, datasets, and setup/verify/teardown scripts.

It deliberately contains **no lesson prose, hints, sample answers, or Aha
callouts**. Those live in the `data-learning` repo, which is what powers the
website. See `data-learning/docs/course-authoring.md` for the wall between the
two repos.

## Layout

```
<stratum-slug>/
  <track-slug>/
    <course-slug>/
      README.md           # course lab orientation + prerequisites
      docker-compose.yml
      .env.example
      data/               # input datasets (with provenance README)
      scripts/
        setup.sh          # idempotent bring-up
        verify.sh         # idempotent health check
        teardown.sh       # stop + remove volumes
      chapter-stubs/      # optional per-chapter scaffolding
```

Slugs match `data-learning/content/strata/...` exactly.

## How a learner uses this repo

```bash
git clone https://github.com/petascalelabs/petascalelabs-lab-setup.git
cd petascalelabs-lab-setup/<stratum>/<track>/<course>/
cp .env.example .env       # edit if needed
./scripts/setup.sh
./scripts/verify.sh
```

Then continue with the course on the website. When done:

```bash
./scripts/teardown.sh
```

## Security note

Datasets in `data/` are synthetic or under permissive licenses (see each
course's `data/README.md`). Do not commit production data, credentials, or
proprietary datasets to this repo. It is **public**.

## Hardware baseline

Most courses target an 8 GB / 4 vCPU laptop with Docker Desktop or equivalent.
Individual `<course>/README.md` files document any course that needs more.
