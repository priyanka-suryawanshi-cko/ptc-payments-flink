# Flink Development

### Don't Panic! 
This may seem a little overwhelming, but there shouldn't be much you'll actually need to get get started. 
This is a template repository, with a setup script that should give you a working scaffold to play with.

Once setup, your skeleton code within the `./src`, and the CI/CD should take care of the majority of your heavy lifting.
Apart from that customising your deployment profile will be editing [values-[env].yaml](./iac/flink) files per desired environment after setting up your repository.

You shouldn't need to change much else...

- This is still rough though, as we find the best way to onboard folk. Feedback is most welcome!

## Requirements
- [AWS CLI](https://docs.aws.amazon.com/cli/latest/userguide/getting-started-install.html)
- [okta-aws-cli](https://checkoutsupport.freshservice.com/support/catalog/items/263) - See further intructions [here](https://checkout.atlassian.net/wiki/spaces/IO/pages/5654350002/Okta+AWS+CLI) if required
- [Docker](https://www.docker.com/products/docker-desktop/)
- [kubectl](https://kubernetes.io/docs/tasks/tools/install-kubectl-macos/)
- gettext: 
```bash
brew install gettext
brew link --force gettext
```

## Creating a New Repository from the Template

In the top right of the current page, select the green button `Use this template`, and choose: `Create a new repository`
From there, you can choose the name of your new repository, and the Github org you wish to be the owner.

If it is selected, de-select the option to `Include all branches`, as this will import all of Data Platform's development branches into your shiny new repository, which is unnecessary.

When you are happy with the settings, click on `Create repository`.

## Local Setup

### Cloning your New Repository

Clone your newly-created repository:

```bash
git clone git@github.com:cko-data-platform/my-new-flink-repository.git
```

Checkout a new branch:

```bash
git checkout -b onboarding
```

This is where we will be working!

### Next Steps

Navigate to the root of your new repository on your local machine, and we can proceed with the following steps.

TLDR: the development flow is in 5 make commands:
```bash
make setup
make credentials
make sql
make localdev-up
make run-sql
```

Depending on choice of language, `make sql` could be `make jar` or `make python`. Similarly, `make run-sql` could be `make run-java` or `make run-python`.


#### Steps in detail

Firstly, to configure your environments:

```bash
make setup
```

This will ask you a number of questions (with default values filled in). The answers to these will be used to define your environment variables.
Once this has run successfully, you will be able to find these in the `iac/flink/` directory.

And log into AWS:

```bash
make credentials
```

This will allow us to access S3 and Kafka for our purposes. Start by logging into the DEV/QA account, and selecting your infrastructure role.
More information on using okta-aws can be found [here](https://checkout.atlassian.net/wiki/spaces/IO/pages/5654350002/Okta+AWS+CLI).

Next we need to build our application. Depending on your choice of language, this will be one of the following:

```bash
make jar
```
```bash
make python
```

```bash
make sql
```

Now we are all set up to start the cluster:

```bash
make localdev-up
```

Note that if this is your first time running Docker locally, you might be required to grant permissions for Docker to access local files in order for this to work.

The AWS profile that will be used here is `[default]`, but you are free to add the argument `AWS_PROFILE="<aws-profile>"` if you prefer to use another profile.

Next you can submit a job to the local cluster by running `make run-{LANGUAGE}` where `{LANGUAGE}` is java, sql or python. For example:
```bash
make run-sql
```

On top of this you can now open an SQL client:

```bash
make sql-client
```

#### Cleaning up

Run `make localdev-down` to stop the cluster and clean up any resources.

#### Iterating over your application locally

After making changes to your application code, you will need to re-build your application and submit it again to the running cluster. Example for SQL:
```bash
make sql
make run-sql
```

This will update the artifact folder mounted to the running cluster, and submit a new job.


### Troubleshooting
> #### SIGFAULT
> Open up your Docker settings and set CPU to 1


Note to execute this in a new instance of your terminal, while the cluster is running from the previous step.
See [examples](Examples.md) of things you can play with!

The AWS profile that will be used here is `[default]`, but you are free to add the argument `AWS_PROFILE="<aws-profile>"` if you prefer to use another profile.

## How do I get my application into AWS?

The first step is to push your code to GitHub. Add all the new and modified files, add a commit message, and push to the `onboarding` branch created earlier.

### Deployment

First, you must onboard your organisation onto the Data Platform's Kubernetes Cluster and the deployment tooling - ArgoCD.
You can find the instructions on how to do so presented in the [Onboard Your GitHub Organisation](https://github.com/cko-data-platform/cdp-streaming-platform?tab=readme-ov-file#Onboard-Your-GitHub-Organisation) section in the [cdp-streaming-platform](https://github.com/cko-data-platform/cdp-streaming-platform) README.

Deployment is done via Terraform and Spacelift, with the use of the `flink_application` module in the [cdp-streaming-platform](https://github.com/cko-data-platform/cdp-streaming-platform/tree/main/terraform_modules/flink_application) repo. Inside `iac` folder, after you have run `make setup`, there should be some boilerplate Terraform code filled out for you to deploy this Flink application. Since this will be a new Spacelift stack, you will also need to register this stack in your root Spacelift stack, [an example of which is here](https://github.com/cko-data-platform/spacelift/blob/2d605d7ca928aa3633b395d0cca4e7ea92d1ee31/stacks.tf#L510-L527).

Finally, you'll need to raise a PR within the [GitHub Runners](https://github.com/cko-core-platform/github-runners) repository to grant your GitHub runners access to a designated S3 bucket owned by the Data Platform team. The permissions you'll need to grant consist of the following:

```
data "aws_iam_policy_document" "s3_policy" {
  statement {
    sid     = "AllowS3ListBucket"
    effect  = "Allow"
    actions = ["s3:ListBucket"]
    resources = [
      "arn:aws:s3:::cko-dp-shared-resources*"
    ]
  }

  statement {
    sid    = "S3WriteAccess"
    effect = "Allow"
    actions = [
      "s3:PutObject",
      "s3:GetObject",
      "s3:DeleteObject"
    ]
    resources = [
      "arn:aws:s3:::cko-dp-shared-resources/flink-lib/*/{namespace}/*"
    ]
  }
}
```

> **Warning**
Be mindful to replace the namespace value with your organisation name, e.g. cko-payments-performance.

If your team is already onboarded, you do not need to carry this step out again; if this is the case, you can continue to the [Onboard Your Flink Application](https://github.com/cko-data-platform/cdp-streaming-platform?tab=readme-ov-file#Onboard-Your-Flink-Application) section to deploy your applicaiton.

### DEV Environment
Upon raising a pull request comparing to the `main` or `master` branch in your new repository, your application will be built and deployed to DEV.

### QA & SBOX Environments
Once you create and push a tag containing the version, of the format `v0.0.0`. See the following section [Semantic Versioning](#semantic-versioning) for more information on how these tags are formatted.

### PROD Environment
Your application will be built and deployed upon creating a release in GitHub. Head over to tags section within the repository and create a release for v4.7.0 as shown below.

![Create release](.templates/images/create_release.png)

Generate release notes by clicking the button shown below and once you verify that the description looks good, click `Publish release`.

:bulb: Make sure `Set as the latest release` is ticked.

![Create release](.templates/images/generate_release_notes.png)

Lastly, head over to releases to view the new release we've just published.

![Create release](.templates/images/release.png)

### Semantic Versioning
It is advised to use [semantic versioning](https://semver.org) for tags, which follows the convention `v<MAJOR>.<MINOR>.<PATCH>`

* e.g. `v4.7.0`

Let's see how `v4.7.0` would evolve in the following scenarios:

- `MAJOR version` must be bumped to `v5.0.0` when you make incompatible changes to application e.g. removing existing functionality. `MINOR` and `PATCH` must be reset to 0.
- `MINOR version` must be bumped to `v4.8.0` when you add functionality to application in a backwards compatible manner. `PATCH` must be reset to 0.
- `PATCH version` must be bumped to `v4.7.1` when you make backwards compatible bug fixes or add variables / outputs which doesn't change the existing state of the application.

:bulb: Versions should only be bumped incrementally. Do not create a version such as `v10.0.0` when the latest is `v4.7.1` for instance.

### Tagging
Once the version number for your new application has been decided, we can create a git tag for the latest version of the `main` branch.

The example below will demonstrate how to add a tag for version `4.7.0` using git commands in your terminal, but you are free to choose your favourite git tool if you are more familiar with using GUI.

:bulb: Make sure you're tagging the latest version of `main`!

```bash
git fetch
git checkout main
git rebase origin/main
git tag v4.7.0
```

Verify that the tag was created
```bash
git show v4.7.0
```

We are now ready to push the tag to GitHub:
```bash
git push origin v4.7.0
```
