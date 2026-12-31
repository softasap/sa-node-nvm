import os

import testinfra.utils.ansible_runner

testinfra_hosts = testinfra.utils.ansible_runner.AnsibleRunner(
    os.environ['MOLECULE_INVENTORY_FILE']).get_hosts('all')


def test_hosts_file(host):
    f = host.file('/etc/hosts')

    assert f.exists
    assert f.user == 'root'
    assert f.group == 'root'


def test_nvm_checkout(host):
    f = host.file(host.run('echo $HOME').stdout.strip() + '/.nvm/nvm.sh')
    assert f.exists


def test_node_via_login_shell(host):
    node = host.run("bash -lc 'node --version'")
    assert node.rc == 0
    assert node.stdout.strip().startswith('v')


def test_nvm_via_login_shell(host):
    nvm = host.run("bash -lc 'nvm --version'")
    assert nvm.rc == 0
    assert nvm.stdout.strip()[0].isdigit()
