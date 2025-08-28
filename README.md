# GitLab Handbook

## Introduction

Welcome to the GitLab Handbook.  This repository contains all of the content
for the Handbook on <https://handbook.gitlab.com/>.

## Development and contribution guidelines

For details on how to run the handbook locally, modify the backend configuration,
add CI/CD and linting jobs, etc., check the handbook development documentation at
<https://handbook.gitlab.com/docs/>

## Running Locally

Running locally should be fairly trivial. You'll need to run these three
commands in order to get the dependencies installed on your machine and
kick off the hugo server.

```bash
# incase you don't have wget already installed
brew install wget

# assuming you have mise installed locally as well
mise install

make view
```

This should start up a locally running version of the site on
`http://localhost:1313`.

When editing content, you should see that your browser window will
automagically redirect to the content page that you're working on with
all of your respective changes.
