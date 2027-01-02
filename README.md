sa-node-nvm
===========

[![Build Status](https://github.com/softasap/sa-node-nvm/workflows/CI/badge.svg?event=push)](https://github.com/softasap/sa-node-nvm/actions?query=workflow%3ACI)

Installs nvm node version manager, and, optionally nodejs with it. Suitable for development. For binary installation see sa-node role.

Migration note (2026-12-29 boilerplate upgrade)
-----------------------------------------------

Defaults were bumped to current upstream versions (version policy §2i):

- `nvm_version`: `0.31.1` → `0.42.0` (latest nvm-sh/nvm release). nvm 0.42
  maps Alpine Linux to the official node `linux-x64-musl` prebuilt tarballs,
  so Alpine users get prebuilt binaries too (no source builds).
- `nodejs_version`: `6.9.2` → `26.15.1` (current LTS "Lithium"). Older
  versions remain installable via the same variable — but mind that
  pre-alpine-musl-support node versions would need a source build on Alpine.
- Alpine specifics: node's official `linux-x64-musl` prebuilts are built with
  GCC >= 13, so on Alpine <= 3.18 (including the 3.18-based
  `generic/alpine319` box) the role exposes the Alpine v3.19 repo and
  uplifts the ABI-stable `libstdc++`/`libgcc`/`libatomic` — musl itself is
  untouched. On Alpine >= 3.19 the extra repo line is inert.

`option_integrate_w_bash` now actually controls the bash hook installation
(the legacy role always wrote it into `~/.profile`); it defaults to `true`
to keep the legacy behavior. `option_nodejs_link_globally` is now implemented
(legacy declared but ignored it). Dropped: unused `nvm_home` default (the
user home is resolved from passwd, so root and non-root users both work).

Variables
---------

```YAML

  # nvm release to install (git checkout from nvm-sh/nvm)
  nvm_version: "0.42.0"
  # node version to install with nvm (exact version or major alias like "26")
  nodejs_version: "26.15.1"
  # user owning ~/.nvm (per-user install)
  deploy_user: "{{ansible_user_id}}"

  option_nodejs_install_with_nvm: false
  # symlink node/npm/npx of the default alias into /usr/local/bin
  option_nodejs_link_globally: false
  # write `source ~/.nvm/nvm.sh` into ~/.profile and ~/.bashrc
  option_integrate_w_bash: true
  # add zsh auto `nvm use` hook into ~/.zshrc
  option_integrate_w_zsh: false

```

Usage example:

```YAML


     - {
         role: "sa-node-nvm",
         nvm_version: "0.42.0"
       }


```

```YAML

     - {

         role: "sa-node-nvm",

         nvm_version: "0.42.0",

         deploy_user: "{{ansible_user_id}}",

         option_nodejs_install_with_nvm: true,
         nodejs_version: "26.15.1",
         option_integrate_w_bash: true,
         option_integrate_w_zsh: true

       }

```

Example of using nvm in further steps:

```YAML

- name: Detect npm
  shell: 'source /home/{{deploy_user}}/.profile && dirname "`which npm`"'
  args:
     executable: /bin/bash
  register: npm_path_detected_raw

- name: WSI Workplace | Install bower
  npm: name=bower state=present version="{{bower.version}}" global=yes
  become: "{{npm_is_global}}"
  environment:
    PATH: "{{npm_path_detected}}:{{ ansible_env.PATH }}"       # can be different depending on nvm version

```

Molecule testing
----------------

Both scenarios (libvirt `default` matrix: ubuntu2404 / debian13 / rocky9 /
alpine319, and docker: ubuntu2404 + ubuntu2604) assert the pinned
`nvm --version` and `node --version` through a non-interactive login shell
and run a node fs round-trip hashing a unique payload to a sha256 compared
against a control-side computed value.

```bash

make molecule-libvirt          # full default scenario (needs vagrant + libvirt)
make molecule-libvirt-converge # iterate converge only
make molecule-docker           # docker scenario (CI uses this)

```

# Windows support

For windows support we expect, that box is prepared for provisioning with ansible (best used with role  https://github.com/softasap/sa-box-bootstrap-win ,
but if you configured the same setup manually will work too )

Example of the typical windows play:

```YAML

vars:
  - root_dir: ..

  - ansible_connection: winrm
  - ansible_ssh_port: 5986
  - ansible_winrm_server_cert_validation: ignore
  - ansible_winrm_transport: ssl


pre_tasks:
  - debug: msg="Pre tasks section"

  - name: gather facts
    setup:

roles:
   - {
       role: "sa-node-nvm"
     }

```

Don't forget, that this is not the exact copy of linux nvm, thus command switches differ.
In particular - activating nvm on windows is `nvm on`

Usage with ansible galaxy workflow
----------------------------------

If you installed the sa-node-nvm role using the command

`
   ansible-galaxy install softasap.sa-node-nvm
`

the role will be available in the folder library/softasap.sa-node-nvm
Please adjust the path accordingly.

```YAML

     - {
         role: "softasap.sa-node-nvm"
       }

```



Copyright and license
---------------------

Code is dual licensed under the [BSD 3 clause] (https://opensource.org/licenses/BSD-3-Clause) and the [MIT License] (http://opensource.org/licenses/MIT). Choose the one that suits you best.

Reach us:

Subscribe for roles updates at [FB] (https://www.facebook.com/SoftAsap/)

Join gitter discussion channel at [Gitter](https://gitter.im/softasap)

Discover other roles at  http://www.softasap.com/roles/registry_generated.html

visit our blog at http://www.softasap.com/blog/archive.html
