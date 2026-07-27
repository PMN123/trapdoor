# JacHammer deployment plan

**Decision:** make one bounded attempt to ship the tested Trapdoor web app through
`jachammer.ai`. Keep the local app as the demo fallback.

**Owner:** P1 publishes the exact integration SHA; the user performs the JacHammer account and
browser steps. P2 does not change client code for hosting.

**Time box:** 20 minutes after the mounted integration and visual gates pass. Hosting must not delay
the 16:30 feature freeze, video, or Devpost draft.

## Why this is a deployment mirror

JacHammer is not a new feature, runtime dependency, or second implementation. It should run the
same pushed commit that passes locally. The sponsor Pro code supplied in chat is redeemed only in
the user's JacHammer account; it is never committed, logged, or placed in a command.

The current full-stack integration uses:

- project entry point `app.jac`;
- local product command `jac start app.jac`;
- deterministic Jac evaluation and regression endpoints from `main.jac`; and
- a visibly labelled cached drafting fallback when no supported model backend is available.

Official Jac documentation confirms that `jac start app.jac` serves a non-default entry file and
that JacHammer is a code-sync deployment platform. It does not document the event-specific
JacHammer browser flow, so follow the current site prompts instead of inventing an API or committing
platform-specific configuration:

- [Jac CLI reference](https://docs.jaseci.org/reference/cli/)
- [Jac Scale release notes](https://docs.jaseci.org/community/release_notes/jac-scale/)

## Gate J0 - do nothing until the app is real

Do not create a deployment from a dirty checkout. P1 published integration base `f9e6d8d`, which
contains `app.jac`, the matching `jac.toml` entry point, and the server/client seam. That is not yet
the deployment SHA: P2 must bring its owned visual work onto that ancestry and complete the
real-browser gate. Deploy only the final combined commit that passes the checks below.

The deployment candidate must pass:

```text
jac check app.jac
jac check main.jac
jac check engine/answer_key.jac
jac check engine/clauses.jac
jac check engine/ead_2022.jac
jac check engine/policy.jac
jac check engine/repair.jac
jac test main.jac -v
jac start app.jac
```

Also require a clean scoped diff, a secrets scan, a pushed branch, and an exact local/remote SHA
match. Do not upload `.jac/`, `.env*`, keys, tokens, or persisted graph data.

## Gate J1 - user-run JacHammer deployment

1. Sign in to `jachammer.ai` in the browser.
2. Redeem the sponsor Pro code supplied in chat on the account or pricing surface.
3. Connect the GitHub repository and select the exact tested branch and SHA. Do not deploy an
   uncommitted working tree or a moving branch whose SHA was not recorded.
4. Let JacHammer read the checked-in `jac.toml`. If it asks for an entry file or start command, use
   `app.jac` or `jac start app.jac`.
5. Do not add `--scale`, Kubernetes configuration, a new package, or a platform adapter unless
   JacHammer's current supported flow explicitly requires it.
6. First deploy with no cloud-model secret. The app must survive an unavailable Ollama backend by
   showing its existing `FALLBACK_CACHED` state honestly.
7. Only after the deterministic hosted flow passes may the user optionally configure a supported
   cloud model through JacHammer's secret UI. Never put that value in Git, chat logs, build logs, or
   a start command.

## Gate J2 - hosted acceptance

Record the public URL and deployed SHA only after all checks pass:

- the root page loads with no blank screen or console error;
- source provenance and MODEL/FALLBACK disclosure are visible;
- the nine-stage path reaches broad rejection, narrow acceptance, freeze, and reveal;
- the broad repair names `C-003` as the escaped control;
- reset succeeds three times from dirty state;
- a reload does not reveal the answer key before the gate;
- the hosted SHA exactly matches the tested pushed SHA; and
- no secret, sponsor code, `.jac/` data, or private repository content is exposed.

If any hosted response differs from the local run, stop. Do not patch around it in the platform
editor. Reproduce locally, fix in the owned source file, validate, commit, push, and redeploy.

## Kill rule and fallback

Stop after 20 minutes or one failed redeploy, whichever comes first. A public host is lower priority
than a working demo.

Fallback:

- run `jac start app.jac` locally;
- record the required 90-second video locally;
- keep a screenshot of the successful local nine-stage run; and
- do not claim the JacHammer tool-usage award unless the public JacHammer URL actually works.

## Submission evidence

If J2 passes, put the following in the Devpost draft and build receipt:

- public JacHammer URL;
- exact deployed commit SHA;
- one sentence: "Built in Jac and deployed through JacHammer";
- screenshot of the hosted final state; and
- the visible fallback/model mode used in the recording.

This deployment changes no walker, endpoint, response shape, legal claim, or ownership boundary.
