# art-certsuite

Out-of-band project for running [konflux-certsuite](https://github.com/redhat-best-practices-for-k8s/konflux-certsuite)
against **ART / Konflux operator artifacts**. ART does not host this pipeline.
Operator owners are not on the hook for Konflux ITS failures.

Stories: [CNFCERT-1472](https://redhat.atlassian.net/browse/CNFCERT-1472) (this repo),
[CNFCERT-1473](https://redhat.atlassian.net/browse/CNFCERT-1473) (digest poller).

Intended production home is `gitlab.cee.redhat.com` (runner on the RDU lab host).
This GitHub repo is the bootstrap until that project exists.

## Onboard an operator (PR / MR)

1. Copy `operators/ptp-operator.yaml` to `operators/<package>.yaml`.
2. Fill in the fields (same names as konflux-certsuite ITS/pipeline params where they exist).
3. Open a PR. CI runs `scripts/validate-operators.sh` and **fails** on missing/invalid fields.
4. After merge, the next poller run ([CNFCERT-1473](https://redhat.atlassian.net/browse/CNFCERT-1473)) picks the operator up.

There is **no** IntegrationTestScenario on the ART Konflux application.

## Field names

Reuse konflux-certsuite params. Do not invent aliases.

| Field | Required | Same as ITS? | Notes |
|-------|----------|--------------|--------|
| `PACKAGE_NAME` | yes | yes | OLM package |
| `CHANNEL_NAME` | no | yes | default `stable` |
| `TEST_BUNDLE_REF` | yes | yes | `URL[@rev][#path]` to owner test bundle |
| `CERTSUITE_LABELS` | no | yes | default `common` |
| `IMAGES_MIRROR_SET_REF` | no | yes | IDMS YAML; empty OK for released `registry.redhat.io` |
| `OCI_PUSH_SECRET` | no | yes | CI secret name, not a value in git |
| `ocpLines` | yes | ART extra | e.g. `["4.22"]` |
| `topology` | yes | ART extra | `crc` \| `hypershift` \| `both` |
| `fbc.konflux.image` | yes | ART extra | Konflux FBC fragment (pre-ART) |
| `fbc.art` | yes | ART extra | How to resolve ART-released catalog |

### ART catalog (do not invent FBC URLs)

ocp-build-data for PTP 4.22 has **operator + bundle only**, no per-operator FBC image.
Use the shipped catalog:

- `fbc.art.kind: operator-index`
- `fbc.art.image: registry.redhat.io/redhat/redhat-operator-index:v4.22`
- `fbc.art.package: ptp-operator`
- `fbc.art.bundleImage: registry.redhat.io/openshift4/ose-ptp-operator-bundle`

If ART later confirms a fragment pullspec, set `kind: fbc-fragment` and that `image`.

## Trigger a dry-run

Until the two-queues worker ([CNFCERT-1475](https://redhat.atlassian.net/browse/CNFCERT-1475)) exists:

1. Actions → **Run workflow** (or GitLab: CI/CD → Run pipeline)
2. Optional input `DRY_RUN_OPERATOR=ptp-operator`

The scheduled job currently prints `hello` (proves clone + runner).

## Runner (GitLab CEE, later)

| | Value |
|--|--------|
| Tag | `rdu-lab` |
| Scope | **this project only** |
| Host | RDU hypervisor from [CNFCERT-1471](https://redhat.atlassian.net/browse/CNFCERT-1471) |

## Secrets (CI variables, never git)

| Variable | Purpose |
|----------|---------|
| Registry pull dockerconfig | `registry.redhat.io`, Quay |
| Quay write robot | [CNFCERT-1466](https://redhat.atlassian.net/browse/CNFCERT-1466) |
| Cluster kubeconfig or CRC creds | [CNFCERT-1474](https://redhat.atlassian.net/browse/CNFCERT-1474) |

## Local validate

```bash
python3 -m pip install pyyaml jsonschema
./scripts/validate-operators.sh
```
