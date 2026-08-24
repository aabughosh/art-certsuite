# art-certsuite

Out-of-band project for running [konflux-certsuite](https://github.com/redhat-best-practices-for-k8s/konflux-certsuite)
against **ART / Konflux operator artifacts**. ART does not host this pipeline.
Operator owners are not on the hook for Konflux ITS failures.

Stories: [CNFCERT-1472](https://redhat.atlassian.net/browse/CNFCERT-1472) (this repo),
[CNFCERT-1473](https://redhat.atlassian.net/browse/CNFCERT-1473) (digest poller).

**Home:** [gitlab.cee.redhat.com/aabugosh/art-certsuite](https://gitlab.cee.redhat.com/aabugosh/art-certsuite)
(GitLab CEE, internal). The GitHub copy is a bootstrap mirror until a team group exists.

The RDU lab runner (`rdu-lab` tag, project-locked) waits on [CNFCERT-1471](https://redhat.atlassian.net/browse/CNFCERT-1471).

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

1. GitLab: **Build → Pipelines → Run pipeline** (optional `DRY_RUN_OPERATOR=ptp-operator`)
2. The scheduled job prints `hello` on the RDU runner once [CNFCERT-1471](https://redhat.atlassian.net/browse/CNFCERT-1471) exists.

## Runners (GitLab CEE)

| Job | When | Tag | Where |
|-----|------|-----|--------|
| `validate-operators` | merge request and push only | `itup-alm-x86` | Shared GitLab CEE instance runners |
| `hello-rdu` | schedule (and manual web) | `rdu-lab` | Project-locked runner on the RDU hypervisor from [CNFCERT-1471](https://redhat.atlassian.net/browse/CNFCERT-1471) |

Scheduled pipelines must not include `validate-operators`. That job waits on instance runners and would block `hello-rdu` (GitLab runs `validate` before `hello` unless `needs: []` is set). The schedule is only the RDU hello placeholder until [CNFCERT-1471](https://redhat.atlassian.net/browse/CNFCERT-1471) registers the `rdu-lab` runner.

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
