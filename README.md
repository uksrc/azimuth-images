# azimuth-images

This repository contains [Packer](https://www.packer.io/) template definitions
for building images for use with [Azimuth](https://github.com/azimuth-cloud/azimuth-images).

Packer starts a machine in OpenStack and provisions it with Ansible.
CI uploads the finished image to object storage.
If you want to use an image from an existing release, download `manifest.json` from the [release assets](https://github.com/azimuth-cloud/azimuth-images/releases).
Look up the image name to find its download URL, checksums, signature bundle and software bill of materials (SBOM).
For Flatcar with system extensions, use `flatcar-sysext-manifest.json` to find the base image and extensions for your Kubernetes version and CPU architecture.
The [community images guide](https://azimuth-config.readthedocs.io/en/stable/configuration/09-community-images/) explains how Azimuth imports images into Glance.

The [repository licence](./LICENSE) covers Azimuth's own build scripts and templates.
When redistributing a built image, check the licences of its base operating system and installed packages.
The linked SBOM lists the software found in the image.

## Pull upstream changes

Keep the repository up date by regularly pulling and merging upstream changes.

Make sure upstream is set to github.com/azimuth-cloud/azimuth-images:

```sh
git remote -v

origin git@github.com:uksrc/azimuth-images.git (fetch)
origin git@github.com:uksrc/azimuth-images.git (push)
upstream https://github.com/azimuth-cloud/azimuth-images (fetch)
upstream https://github.com/azimuth-cloud/azimuth-images (push)
```

If upstream is not set add it using:

```sh
git remote add upstream https://github.com/azimuth-cloud/azimuth-images

git remote -v

git fetch upstream
```

Check the upstream releases and decide which tag you want to merge e.g. 0.38.0. Create a branch for the changes and merge in the tag:

```sh
git checkout -b pog-123-merge-upstream-release-0.38.0
git merge 0.38.0
```

Carefully check all the changes and resolve any conflicts, being careful to retain local edits where appropriate.

When you are happy commit the changes, push the branch and create an MR. Test images will be automatically built by the pipeline for MRs that are ready for review i.e. not draft. Clean out any old/unused images that are no longer required.

You can also create an image manually.

## Building an image manually

Before building an image, you must configure OpenStack authentication, using either
an RC file or `clouds.yaml`, e.g.:

```sh
export OS_CLOUD=openstack
```

The build script loads the shared settings in [env/base](./env/base/), then applies overrides from `env/$ENVIRONMENT`.
For examples of cloud-specific networks and Packer variable files, see [env/arcus](./env/arcus/) and [env/leafcloud](./env/leafcloud/).

Install Packer and initialise its plugins from the root of the repository:

```sh
packer init ./config.pkr.hcl
```

The build also needs `jq` and, for conversion to QCOW2, `qemu-img`.
For Kubernetes images, initialise the image-builder submodule with `git submodule update --init --recursive`.

Next, install [uv](https://docs.astral.sh/uv/) and use it to create a virtual
environment and install the Python and Ansible dependencies:

```sh
uv sync
source .venv/bin/activate

ansible-galaxy install -f -r requirements.yml
```

Finally, set up an environment using the `arcus` environment for inspiration.

You can then build images using the `./bin/build-image` script. This script expects the
following environment variables to be set:

- `ENVIRONMENT` - the environment to use
- `PACKER_TEMPLATE` - the Packer template in `packer` to use
- `ENV_VAR_FILES` - the environment variable files to include

The values for `PACKER_TEMPLATE` and `ENV_VAR_FILES` can be determined by looking at
[the defined builds](./.github/builds.yaml).

For example, to build a workstation image, the following command can be used:

```sh
ENVIRONMENT=myenv \
PACKER_TEMPLATE=linux-desktop \
ENV_VAR_FILES=common,kvm,linux,ubuntu-noble \
./bin/build-image
```

The workstation build downloads the image, removes the build copy from OpenStack and leaves a `.qcow2` file in the current directory.

## Developing locally

To run the GitHub Actions linters locally, use:

```sh
docker run --rm \
    -e RUN_LOCAL=true \
    --env-file "super-linter.env" \
    -v "$(pwd)":/tmp/lint \
    ghcr.io/super-linter/super-linter:slim-v8.6.0
```

```sh
ansible-lint -c .ansible-lint.yml ansible/
```

To run the tests and type checks for the Python scripts in `bin/`, use:

```sh
uv run pytest
uv run mypy
```
