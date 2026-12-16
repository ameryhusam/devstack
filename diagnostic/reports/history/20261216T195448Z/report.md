# Telecom Cloud Project Diagnostic
Report ID: 20261216T195448Z
Collected UTC: 2026-12-16T19:55:13Z
Host: srv2238372
Branch: vm-review-20261216
Commit: a06003b1287251d223e795a9a11b4d2feaf2ed46

## Modules
- system: collected; see detailed module report
- virtualization: collected; see detailed module report
- openstack: collected; see detailed module report
- nova: collected; see detailed module report
- infrastructure: collected; see detailed module report
- kubernetes: collected; see detailed module report
- telecom: collected; see detailed module report
- monitoring: collected; see detailed module report
- project: collected; see detailed module report

## system


========== HOST ==========
2026-12-16T19:54:48Z
 Static hostname: srv2238372
       Icon name: computer-vm
         Chassis: vm 🖴
      Machine ID: 0afdff578d4e458aa8e3862f94a27852
         Boot ID: bf90e9ee8161454bb538039c7df10115
  Virtualization: kvm
Operating System: Ubuntu 26.04.1 LTS
          Kernel: Linux 7.0.0-44-generic
    Architecture: x86-64
 Hardware Vendor: QEMU
  Hardware Model: Standard PC _i440FX + PIIX, 1996_
Hardware Version: pc-i440fx-11.1
Firmware Version: rel-1.17.0-0-gb52ca86e094d-prebuilt.qemu.org
   Firmware Date: Tue 2014-04-01
    Firmware Age: 12y 8month 2w 2d
Linux srv2238372 7.0.0-44-generic #44-Ubuntu SMP PREEMPT_DYNAMIC Fri Nov  6 02:38:04 UTC 2026 x86_64 GNU/Linux
PRETTY_NAME="Ubuntu 26.04.1 LTS"
VERSION_ID="26.04"
VERSION_CODENAME=resolute

========== CPU MEMORY STORAGE ==========

$ nproc
2
[exit_code=0]

$ free -h
               total        used        free      shared  buff/cache   available
Mem:           7.7Gi       4.7Gi       2.0Gi        13Mi       1.3Gi       3.0Gi
Swap:           11Gi       3.5Gi       8.5Gi
[exit_code=0]

$ df -hT
Filesystem     Type   Size  Used Avail Use% Mounted on
tmpfs          tmpfs  1.6G  2.1M  1.6G   1% /run
/dev/sda1      ext4    96G   67G   30G  70% /
tmpfs          tmpfs  3.9G  200K  3.9G   1% /dev/shm
tmpfs          tmpfs  3.9G  5.2M  3.9G   1% /tmp
/dev/sda13     ext4   989M  152M  770M  17% /boot
/dev/sda15     vfat   105M  6.3M   99M   7% /boot/efi
none           tmpfs  1.0M     0  1.0M   0% /run/credentials/serial-getty@ttyS0.service
none           tmpfs  1.0M     0  1.0M   0% /run/credentials/getty@tty1.service
none           tmpfs  1.0M     0  1.0M   0% /run/credentials/systemd-resolved.service
none           tmpfs  1.0M     0  1.0M   0% /run/credentials/systemd-networkd.service
tmpfs          tmpfs  512M  123M  390M  24% /opt/stack/data/etcd
tmpfs          tmpfs  794M  4.0K  794M   1% /run/user/0
none           tmpfs  1.0M     0  1.0M   0% /run/credentials/systemd-journald.service
[exit_code=0]

$ lsblk -o NAME\,TYPE\,SIZE\,FSTYPE\,MOUNTPOINTS
NAME                                                                    TYPE  SIZE FSTYPE      MOUNTPOINTS
loop0                                                                   loop   30G LVM2_member 
├─stack--volumes--lvmdriver--1-stack--volumes--lvmdriver--1--pool_tmeta lvm    32M             
│ └─stack--volumes--lvmdriver--1-stack--volumes--lvmdriver--1--pool     lvm  28.5G             
└─stack--volumes--lvmdriver--1-stack--volumes--lvmdriver--1--pool_tdata lvm  28.5G             
  └─stack--volumes--lvmdriver--1-stack--volumes--lvmdriver--1--pool     lvm  28.5G             
sda                                                                     disk  100G             
├─sda1                                                                  part 98.9G ext4        /
├─sda13                                                                 part 1023M ext4        /boot
├─sda14                                                                 part    4M             
└─sda15                                                                 part  106M vfat        /boot/efi
sr0                                                                     rom     4M iso9660     
[exit_code=0]

========== VIRTUALIZATION ==========
kvm
/dev/kvm absent
filename:       /lib/modules/7.0.0-44-generic/kernel/net/sctp/sctp.ko.zst
license:        GPL
description:    Support for the SCTP protocol (RFC2960)
author:         Linux Kernel SCTP developers <linux-sctp@vger.kernel.org>
alias:          net-pf-10-proto-132
alias:          net-pf-2-proto-132
srcversion:     D47EEDBA965E0FE16A41F9F
depends:        udp_tunnel,ip6_udp_tunnel
sctp 516096 11 sctp_diag, Live 0x0000000000000000
ip6_udp_tunnel 16384 2 sctp,vxlan, Live 0x0000000000000000
udp_tunnel 36864 2 sctp,vxlan, Live 0x0000000000000000

========== NETWORK ==========

$ ip -brief link
lo               UNKNOWN        00:00:00:00:00:00 <LOOPBACK,UP,LOWER_UP> 
eth0             UP             80:e8:d4:c7:37:a4 <BROADCAST,MULTICAST,UP,LOWER_UP> 
br-e238bff1cac5  DOWN           ce:d8:8f:00:cb:38 <NO-CARRIER,BROADCAST,MULTICAST,UP> 
virbr0           DOWN           52:54:00:48:ea:26 <NO-CARRIER,BROADCAST,MULTICAST,UP> 
ovs-system       DOWN           62:6e:e3:d5:5c:d9 <BROADCAST,MULTICAST> 
br-int           DOWN           62:0a:a4:d7:b5:23 <BROADCAST,MULTICAST> 
br-ex            UNKNOWN        2a:8a:20:e6:17:40 <BROADCAST,MULTICAST,UP,LOWER_UP> 
tap9bccf798-01   DOWN           fa:16:3e:b0:cb:1c <NO-CARRIER,BROADCAST,MULTICAST,UP> 
tap2c69d0ef-31   DOWN           fa:16:3e:07:b1:9d <NO-CARRIER,BROADCAST,MULTICAST,UP> 
[exit_code=0]

$ ip -brief address
lo               UNKNOWN        127.0.0.1/8 ::1/128 
eth0             UP             179.67.230.27/24 2a02:4780:7e:72b::1/48 fe80::82e8:d4ff:fec7:37a4/64 
br-e238bff1cac5  DOWN           172.18.0.1/16 fe80::ccd8:8fff:fe00:cb38/64 
virbr0           DOWN           192.168.122.1/24 
ovs-system       DOWN           
br-int           DOWN           
br-ex            UNKNOWN        172.24.4.1/24 2001:db8::2/64 fe80::288a:20ff:fee6:1740/64 
tap9bccf798-01   DOWN           
tap2c69d0ef-31   DOWN           
[exit_code=0]

$ ip route
default via 179.67.230.254 dev eth0 proto static 
172.18.0.0/16 dev br-e238bff1cac5 proto kernel scope link src 172.18.0.1 linkdown 
172.24.4.0/24 dev br-ex proto kernel scope link src 172.24.4.1 
179.67.230.0/24 dev eth0 proto kernel scope link src 179.67.230.27 
192.168.100.0/24 via 172.24.4.167 dev br-ex 
192.168.122.0/24 dev virbr0 proto kernel scope link src 192.168.122.1 linkdown 
[exit_code=0]

========== FAILED UNITS ==========

$ systemctl --failed --no-pager
  UNIT                                                                          LOAD   ACTIVE SUB    DESCRIPTION
● docker-24fba42d7c5fb477c2db7457bffbdfb92cc322f4d13eca86a6afd2af7c5cc6e5.scope loaded failed failed libcontainer container 24fba42d7c5fb477c2db7457bffbdfb92cc322f4d13eca86a6afd2af7c5cc6e5
● docker-2e6d6b302b33cbb42b1aae035aeee283a990325c969006d52250fb1dd98a08cb.scope loaded failed failed libcontainer container 2e6d6b302b33cbb42b1aae035aeee283a990325c969006d52250fb1dd98a08cb
● docker-9ee96f98445bda099c2b3da391ae7c1f995636b9646c679e38635ff705bc4770.scope loaded failed failed libcontainer container 9ee96f98445bda099c2b3da391ae7c1f995636b9646c679e38635ff705bc4770
● docker-a1230cc87e4ea8dcaec25d268501072f2dd9a5b6a9cd407b59ecc29110827a06.scope loaded failed failed libcontainer container a1230cc87e4ea8dcaec25d268501072f2dd9a5b6a9cd407b59ecc29110827a06
● devstack@n-cpu.service                                                        loaded failed failed Devstack devstack@n-cpu.service

Legend: LOAD   → Reflects whether the unit definition was properly loaded.
        ACTIVE → The high-level unit activation state, i.e. generalization of SUB.
        SUB    → The low-level unit activation state, values depend on unit type.

5 loaded units listed.
[exit_code=0]

## virtualization


========== LIBVIRT ==========

$ sudo virsh version
Compiled against library: libvirt 12.0.0
Using library: libvirt 12.0.0
Using API: QEMU 12.0.0
Running hypervisor: QEMU 10.2.1

[exit_code=0]

$ sudo virsh list --all
 Id   Name                                            State
----------------------------------------------------------------
 -    instance-32290777-41dd-45f3-a963-87c0f923e316   shut off
 -    instance-73d52d51-cb43-4786-b21c-0970d1461cea   shut off

[exit_code=0]

$ sudo virsh pool-list --all
 Name   State   Autostart
---------------------------

[exit_code=0]
DOMAIN 32290777-41dd-45f3-a963-87c0f923e316
Id:             -
Name:           instance-32290777-41dd-45f3-a963-87c0f923e316
UUID:           32290777-41dd-45f3-a963-87c0f923e316
OS Type:        hvm
State:          shut off
CPU(s):         2
Max memory:     2097152 KiB
Used memory:    2097152 KiB
Persistent:     yes
Autostart:      disable
Autostart Once: disable
Managed save:   no
Security model: apparmor
Security DOI:   0

 Type   Device   Target   Source
----------------------------------------------------------------------------------------------------
 file   disk     vda      /opt/stack/data/nova/instances/32290777-41dd-45f3-a963-87c0f923e316/disk

 Interface        Type       Source   Model    MAC
------------------------------------------------------------------
 tap9bccf798-01   ethernet   -        virtio   fa:16:3e:b0:cb:1c

DOMAIN 73d52d51-cb43-4786-b21c-0970d1461cea
Id:             -
Name:           instance-73d52d51-cb43-4786-b21c-0970d1461cea
UUID:           73d52d51-cb43-4786-b21c-0970d1461cea
OS Type:        hvm
State:          shut off
CPU(s):         2
Max memory:     2097152 KiB
Used memory:    2097152 KiB
Persistent:     yes
Autostart:      disable
Autostart Once: disable
Managed save:   no
Security model: apparmor
Security DOI:   0

 Type   Device   Target   Source
----------------------------------------------------------------------------------------------------
 file   disk     vda      /opt/stack/data/nova/instances/73d52d51-cb43-4786-b21c-0970d1461cea/disk

 Interface        Type       Source   Model    MAC
------------------------------------------------------------------
 tap2c69d0ef-31   ethernet   -        virtio   fa:16:3e:07:b1:9d


========== NOVA INSTANCE FILES ==========
d stack:libvirt 4096 2026-12-16T17:40 /opt/stack/data/nova/instances/32290777-41dd-45f3-a963-87c0f923e316
f stack:libvirt 86 2026-12-13T17:34 /opt/stack/data/nova/instances/32290777-41dd-45f3-a963-87c0f923e316/disk.info
f root:root 104841 2026-12-16T18:14 /opt/stack/data/nova/instances/32290777-41dd-45f3-a963-87c0f923e316/console.log
f stack:libvirt 4681433088 2026-12-16T18:14 /opt/stack/data/nova/instances/32290777-41dd-45f3-a963-87c0f923e316/disk
d stack:libvirt 4096 2026-12-14T17:45 /opt/stack/data/nova/instances/_base
f libvirt-qemu:kvm 3758096384 2026-12-14T19:07 /opt/stack/data/nova/instances/_base/e1924989b77528f30c19f6cf634a760ecbda85f6
f stack:libvirt 34 2026-12-15T06:34 /opt/stack/data/nova/instances/compute_nodes
d stack:libvirt 4096 2026-12-14T15:02 /opt/stack/data/nova/instances/locks
f stack:libvirt 0 2026-12-13T17:34 /opt/stack/data/nova/instances/locks/nova-e1924989b77528f30c19f6cf634a760ecbda85f6
f stack:libvirt 0 2026-12-13T15:45 /opt/stack/data/nova/instances/locks/nova-swap_4096
f stack:libvirt 0 2026-12-09T18:27 /opt/stack/data/nova/instances/locks/nova-storage-registry-lock
d stack:libvirt 4096 2026-12-16T17:40 /opt/stack/data/nova/instances/73d52d51-cb43-4786-b21c-0970d1461cea
f stack:libvirt 86 2026-12-13T17:34 /opt/stack/data/nova/instances/73d52d51-cb43-4786-b21c-0970d1461cea/disk.info
f root:root 104877 2026-12-16T18:14 /opt/stack/data/nova/instances/73d52d51-cb43-4786-b21c-0970d1461cea/console.log
f stack:libvirt 1849229312 2026-12-16T18:14 /opt/stack/data/nova/instances/73d52d51-cb43-4786-b21c-0970d1461cea/disk

## openstack


========== OPENSTACK API ==========

$ openstack --version
openstack 10.7.0
[exit_code=0]
OS_AUTH_URL is set; value withheld
--- openstack compute service list --long ---

--- openstack hypervisor list --long ---

--- openstack server list --all-projects --long ---

--- openstack project list --long ---
+----------------------------------+--------------------+-----------+-----------------------------------------------+---------+
| ID                               | Name               | Domain ID | Description                                   | Enabled |
+----------------------------------+--------------------+-----------+-----------------------------------------------+---------+
| 2e223899fc8a43c78b6f9642b76cdc7e | service            | default   |                                               | True    |
| 3f4305a6c6c14f1ca6751bd2e0886de3 | demo               | default   |                                               | True    |
| 582d8de966584f0b83ff18e7a34fdc61 | alt_demo           | default   |                                               | True    |
| ab3ec07b3bfb460c9e5d76831c3f470f | admin              | default   | Bootstrap project for initializing the cloud. | True    |
| ea5783194740445fb8e0eae002ecc0b9 | invisible_to_admin | default   |                                               | True    |
+----------------------------------+--------------------+-----------+-----------------------------------------------+---------+
--- openstack image list --long ---

--- openstack network list --long ---
+--------------------------------------+---------+--------+----------------------------------+-------+--------+----------------------------------------------------------------------------+--------------+-------------+--------------------+------+
| ID                                   | Name    | Status | Project                          | State | Shared | Subnets                                                                    | Network Type | Router Type | Availability Zones | Tags |
+--------------------------------------+---------+--------+----------------------------------+-------+--------+----------------------------------------------------------------------------+--------------+-------------+--------------------+------+
| 06264a26-6af3-40a6-9819-4ea6dc2b1dc7 | public  | ACTIVE | ab3ec07b3bfb460c9e5d76831c3f470f | UP    | False  | 3bd3f33b-4bc0-4356-8c99-27247dc8a6af, 835ab98f-4b35-4787-a408-b8d969dc9cc7 | flat         | External    |                    |      |
| fb4424c2-583c-42bd-a25f-d4cc6d0cedcd | private | ACTIVE | 3f4305a6c6c14f1ca6751bd2e0886de3 | UP    | False  | 78022c7b-6958-4589-bc20-618d29fc463e, acf048b9-a2f9-4834-9178-a7580c9510fc | geneve       | Internal    |                    |      |
+--------------------------------------+---------+--------+----------------------------------+-------+--------+----------------------------------------------------------------------------+--------------+-------------+--------------------+------+
--- openstack subnet list ---
+--------------------------------------+---------------------+--------------------------------------+---------------------+
| ID                                   | Name                | Network                              | Subnet              |
+--------------------------------------+---------------------+--------------------------------------+---------------------+
| 3bd3f33b-4bc0-4356-8c99-27247dc8a6af | public-subnet       | 06264a26-6af3-40a6-9819-4ea6dc2b1dc7 | 172.24.4.0/24       |
| 78022c7b-6958-4589-bc20-618d29fc463e | private-subnet      | fb4424c2-583c-42bd-a25f-d4cc6d0cedcd | 10.0.0.0/26         |
| 835ab98f-4b35-4787-a408-b8d969dc9cc7 | ipv6-public-subnet  | 06264a26-6af3-40a6-9819-4ea6dc2b1dc7 | 2001:db8::/64       |
| acf048b9-a2f9-4834-9178-a7580c9510fc | ipv6-private-subnet | fb4424c2-583c-42bd-a25f-d4cc6d0cedcd | fdf3:7e1a:b2c9::/64 |
+--------------------------------------+---------------------+--------------------------------------+---------------------+
--- openstack router list --long ---
+--------------------------------------+---------+--------+-------+----------------------------------+------+--------+-----------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------+--------------------+------+
| ID                                   | Name    | Status | State | Project                          | HA   | Routes | External gateway info                                                                                                                                                                                                                                                       | Availability zones | Tags |
+--------------------------------------+---------+--------+-------+----------------------------------+------+--------+-----------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------+--------------------+------+
| edc21760-44ed-4732-8bdd-6ae45014eb1f | router1 | ACTIVE | UP    | 3f4305a6c6c14f1ca6751bd2e0886de3 | True |        | {"network_id": "06264a26-6af3-40a6-9819-4ea6dc2b1dc7", "external_fixed_ips": [{"subnet_id": "3bd3f33b-4bc0-4356-8c99-27247dc8a6af", "ip_address": "172.24.4.39"}, {"subnet_id": "835ab98f-4b35-4787-a408-b8d969dc9cc7", "ip_address": "2001:db8::1"}], "enable_snat": true} |                    |      |
+--------------------------------------+---------+--------+-------+----------------------------------+------+--------+-----------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------+--------------------+------+
--- openstack port list --long ---
+--------------------------------------+------+-------------------+-----------------------------------------------------------------------------------------------------+--------+-----------------+--------------------------+------+----------------+
| ID                                   | Name | MAC Address       | Fixed IP Addresses                                                                                  | Status | Security Groups | Device Owner             | Tags | Trunk subports |
+--------------------------------------+------+-------------------+-----------------------------------------------------------------------------------------------------+--------+-----------------+--------------------------+------+----------------+
| 10fb1582-6caf-45e5-9457-eebd664aef79 |      | fa:16:3e:5c:9d:02 | ip_address='fdf3:7e1a:b2c9::1', subnet_id='acf048b9-a2f9-4834-9178-a7580c9510fc'                    | DOWN   |                 | network:router_interface |      |                |
| 5e33815d-d510-40dd-a401-f5e3667360bd |      | fa:16:3e:76:59:b1 | ip_address='10.0.0.2', subnet_id='78022c7b-6958-4589-bc20-618d29fc463e'                             | DOWN   |                 | network:distributed      |      |                |
|                                      |      |                   | ip_address='fdf3:7e1a:b2c9:0:f816:3eff:fe76:59b1', subnet_id='acf048b9-a2f9-4834-9178-a7580c9510fc' |        |                 |                          |      |                |
| 74228f81-9100-435b-8524-446240367a2a |      | fa:16:3e:d4:ae:a4 | ip_address='10.0.0.1', subnet_id='78022c7b-6958-4589-bc20-618d29fc463e'                             | DOWN   |                 | network:router_interface |      |                |
| a7ec5825-8f88-4831-b4a2-26bb06dc123f |      | fa:16:3e:c5:c3:e8 | ip_address='172.24.4.39', subnet_id='3bd3f33b-4bc0-4356-8c99-27247dc8a6af'                          | DOWN   |                 | network:router_gateway   |      |                |
|                                      |      |                   | ip_address='2001:db8::1', subnet_id='835ab98f-4b35-4787-a408-b8d969dc9cc7'                          |        |                 |                          |      |                |
| a9628394-a7e9-437c-a42b-02a3343da2a4 |      | fa:16:3e:75:26:e4 |                                                                                                     | DOWN   |                 | network:distributed      |      |                |
+--------------------------------------+------+-------------------+-----------------------------------------------------------------------------------------------------+--------+-----------------+--------------------------+------+----------------+
--- openstack volume list --long ---

--- openstack endpoint list ---
+----------------------------------+-----------+--------------+-----------------+---------+-----------+-------------------------------------------------+
| ID                               | Region    | Service Name | Service Type    | Enabled | Interface | URL                                             |
+----------------------------------+-----------+--------------+-----------------+---------+-----------+-------------------------------------------------+
| 2d789609e4bf4b0998e89a8e1e8d43cc | RegionOne | barbican     | key-manager     | True    | admin     | http://179.67.230.27/key-manager                |
| 35f2766bcade4374b7d7ae8bffc2d8a8 | RegionOne | heat         | orchestration   | True    | public    | http://179.67.230.27/heat-api/v1/$(project_id)s |
| 37cf0b85e5834f1484686b5ea3f4102b | RegionOne | barbican     | key-manager     | True    | public    | http://179.67.230.27/key-manager                |
| 3955c087553e4ffa8487c0100488e4ea | RegionOne | placement    | placement       | True    | public    | http://179.67.230.27/placement                  |
| 45a8cd0db73f4c3fa1b39bddf0c39b7d | RegionOne | barbican     | key-manager     | True    | internal  | http://179.67.230.27/key-manager                |
| 61d34437a53d46d699e27a77be22c520 | RegionOne | cinder       | block-storage   | True    | public    | http://179.67.230.27/volume/v3                  |
| 8b7fe037a2c942d79b85e628cf2579aa | RegionOne | glance       | image           | True    | public    | http://179.67.230.27/image                      |
| 9479705ae04f4ad39e8afc97d8dcfc7c | RegionOne | magnum       | container-infra | True    | public    | http://179.67.230.27/container-infra/v1         |
| 9582c8cc870042249d49dbe61651aab7 | RegionOne | heat-cfn     | cloudformation  | True    | public    | http://179.67.230.27/heat-api-cfn/v1            |
| a21a5f6789f9451c90866c6a5380ffa6 | RegionOne | nova_legacy  | compute_legacy  | True    | public    | http://179.67.230.27/compute/v2/$(project_id)s  |
| b4edacddc2fe48cfbc028855ee1feced | RegionOne | neutron      | network         | True    | public    | http://179.67.230.27/networking                 |
| c5db46dc3bb24be78c3b9dff86ca824d | RegionOne | keystone     | identity        | True    | public    | http://179.67.230.27/identity                   |
| d7ca724f7f6d4cf1be49e783426b3469 | RegionOne | nova         | compute         | True    | public    | http://179.67.230.27/compute/v2.1               |
+----------------------------------+-----------+--------------+-----------------+---------+-----------+-------------------------------------------------+

## nova


========== NOVA SAFE CONFIGURATION ==========
[/etc/nova/nova.conf]
[DEFAULT] compute_driver = libvirt.LibvirtDriver
[DEFAULT] transport_url=<value withheld>
[DEFAULT] instances_path = /opt/stack/data/nova/instances
[DEFAULT] my_ip = 179.67.230.27
[database] connection=<value withheld>
[api_database] connection=<value withheld>
[cache] enabled = True
[oslo_messaging_notifications] transport_url=<value withheld>
[libvirt] virt_type = qemu
[/etc/nova/nova-cpu.conf]
[DEFAULT] compute_driver = libvirt.LibvirtDriver
[DEFAULT] transport_url=<value withheld>
[DEFAULT] instances_path = /opt/stack/data/nova/instances
[DEFAULT] my_ip = 179.67.230.27
[cache] enabled = True
[oslo_messaging_notifications] transport_url=<value withheld>
[libvirt] virt_type = qemu

========== NOVA CELLS ==========

$ /opt/stack/data/venv/bin/nova-manage --config-file /etc/nova/nova.conf cell_v2 list_cells
Quorum queues are disabled (rabbit_quorum_queue and rabbit_transient_quorum_queue set to False). rabbit_quorum_queue and rabbit_transient_quorum_queue will default to True in a future release, which needs the existing queues and exchanges to be removed first. RabbitMQ 4.3.0 and later refuse to create the transient non-exclusive queues this configuration declares.
Quorum queues are disabled (rabbit_quorum_queue and rabbit_transient_quorum_queue set to False). rabbit_quorum_queue and rabbit_transient_quorum_queue will default to True in a future release, which needs the existing queues and exchanges to be removed first. RabbitMQ 4.3.0 and later refuse to create the transient non-exclusive queues this configuration declares.
INFO dbcounter [[01;36mNone req-b28a2255-4597-46c1-b7f7-7e05bfe65083 [00;36mNone None] [01;35mRegistered counter for database nova_api[00m
DEBUG dbcounter [[00;36m-] [01;35m[2192476] Writer thread running[00m [00;33m{{(pid=2192476) stat_writer /opt/stack/data/venv/lib/python3.14/site-packages/dbcounter.py:102}}[00m
+-------+--------------------------------------+---------------------------------------------------------+------------------------------------------------------------------------------+----------+
|  Name |                 UUID                 |                      Transport URL                      |                             Database Connection                              | Disabled |
+-------+--------------------------------------+---------------------------------------------------------+------------------------------------------------------------------------------+----------+
| cell0 | 00000000-0000-0000-0000-000000000000 |                          none:/                         | mysql+pymysql://root:****@127.0.0.1/nova_cell0?charset=utf8&plugin=dbcounter |  False   |
| cell1 | 4b4cb6b7-f5d1-4dc9-82fb-13f74a1a7d8b | rabbit://stackrabbit:****@179.67.230.27:5672/nova_cell1 | mysql+pymysql://root:****@127.0.0.1/nova_cell1?charset=utf8&plugin=dbcounter |  False   |
+-------+--------------------------------------+---------------------------------------------------------+------------------------------------------------------------------------------+----------+
[exit_code=0]

$ /opt/stack/data/venv/bin/nova-manage --config-file /etc/nova/nova.conf cell_v2 list_hosts
Quorum queues are disabled (rabbit_quorum_queue and rabbit_transient_quorum_queue set to False). rabbit_quorum_queue and rabbit_transient_quorum_queue will default to True in a future release, which needs the existing queues and exchanges to be removed first. RabbitMQ 4.3.0 and later refuse to create the transient non-exclusive queues this configuration declares.
Quorum queues are disabled (rabbit_quorum_queue and rabbit_transient_quorum_queue set to False). rabbit_quorum_queue and rabbit_transient_quorum_queue will default to True in a future release, which needs the existing queues and exchanges to be removed first. RabbitMQ 4.3.0 and later refuse to create the transient non-exclusive queues this configuration declares.
INFO dbcounter [[01;36mNone req-8624c9f7-62ed-42cd-a510-38ef1ef4d223 [00;36mNone None] [01;35mRegistered counter for database nova_api[00m
DEBUG dbcounter [[00;36m-] [01;35m[2192488] Writer thread running[00m [00;33m{{(pid=2192488) stat_writer /opt/stack/data/venv/lib/python3.14/site-packages/dbcounter.py:102}}[00m
+-----------+-----------+----------+
| Cell Name | Cell UUID | Hostname |
+-----------+-----------+----------+
+-----------+-----------+----------+
[exit_code=0]

========== NOVA SERVICE STATES ==========

$ systemctl show devstack@n-api.service --no-pager -p LoadState -p ActiveState -p SubState -p Result
LoadState=loaded
ActiveState=active
SubState=running
Result=success
[exit_code=0]

$ systemctl show devstack@n-api-meta.service --no-pager -p LoadState -p ActiveState -p SubState -p Result
LoadState=loaded
ActiveState=active
SubState=running
Result=success
[exit_code=0]

$ systemctl show devstack@n-cond-cell1.service --no-pager -p LoadState -p ActiveState -p SubState -p Result
LoadState=loaded
ActiveState=active
SubState=running
Result=success
[exit_code=0]

$ systemctl show devstack@n-cpu.service --no-pager -p LoadState -p ActiveState -p SubState -p Result
LoadState=loaded
ActiveState=failed
SubState=failed
Result=exit-code
[exit_code=0]

========== NOVA ERROR JOURNAL ==========
[devstack@n-api]
[devstack@n-cond-cell1]
Dec 16 19:51:57 srv2238372 nova-conductor[1625789]: ERROR nova.servicegroup.drivers.db [-] The services table record for the nova-conductor service on host srv2238372 is gone. You either need to stop this service if it should be deleted or restart it to recreate the record in the database.: nova.exception.ServiceNotFound: Service 1 could not be found.
Dec 16 19:52:00 srv2238372 nova-conductor[1625786]: ERROR nova.servicegroup.drivers.db [-] The services table record for the nova-conductor service on host srv2238372 is gone. You either need to stop this service if it should be deleted or restart it to recreate the record in the database.: nova.exception.ServiceNotFound: Service 1 could not be found.
Dec 16 19:52:07 srv2238372 nova-conductor[1625789]: ERROR nova.servicegroup.drivers.db [-] The services table record for the nova-conductor service on host srv2238372 is gone. You either need to stop this service if it should be deleted or restart it to recreate the record in the database.: nova.exception.ServiceNotFound: Service 1 could not be found.
Dec 16 19:52:10 srv2238372 nova-conductor[1625786]: ERROR nova.servicegroup.drivers.db [-] The services table record for the nova-conductor service on host srv2238372 is gone. You either need to stop this service if it should be deleted or restart it to recreate the record in the database.: nova.exception.ServiceNotFound: Service 1 could not be found.
Dec 16 19:52:17 srv2238372 nova-conductor[1625789]: ERROR nova.servicegroup.drivers.db [-] The services table record for the nova-conductor service on host srv2238372 is gone. You either need to stop this service if it should be deleted or restart it to recreate the record in the database.: nova.exception.ServiceNotFound: Service 1 could not be found.
Dec 16 19:52:20 srv2238372 nova-conductor[1625786]: ERROR nova.servicegroup.drivers.db [-] The services table record for the nova-conductor service on host srv2238372 is gone. You either need to stop this service if it should be deleted or restart it to recreate the record in the database.: nova.exception.ServiceNotFound: Service 1 could not be found.
Dec 16 19:52:27 srv2238372 nova-conductor[1625789]: ERROR nova.servicegroup.drivers.db [-] The services table record for the nova-conductor service on host srv2238372 is gone. You either need to stop this service if it should be deleted or restart it to recreate the record in the database.: nova.exception.ServiceNotFound: Service 1 could not be found.
Dec 16 19:52:30 srv2238372 nova-conductor[1625786]: ERROR nova.servicegroup.drivers.db [-] The services table record for the nova-conductor service on host srv2238372 is gone. You either need to stop this service if it should be deleted or restart it to recreate the record in the database.: nova.exception.ServiceNotFound: Service 1 could not be found.
Dec 16 19:52:37 srv2238372 nova-conductor[1625789]: ERROR nova.servicegroup.drivers.db [-] The services table record for the nova-conductor service on host srv2238372 is gone. You either need to stop this service if it should be deleted or restart it to recreate the record in the database.: nova.exception.ServiceNotFound: Service 1 could not be found.
Dec 16 19:52:40 srv2238372 nova-conductor[1625786]: ERROR nova.servicegroup.drivers.db [-] The services table record for the nova-conductor service on host srv2238372 is gone. You either need to stop this service if it should be deleted or restart it to recreate the record in the database.: nova.exception.ServiceNotFound: Service 1 could not be found.
Dec 16 19:52:47 srv2238372 nova-conductor[1625789]: ERROR nova.servicegroup.drivers.db [-] The services table record for the nova-conductor service on host srv2238372 is gone. You either need to stop this service if it should be deleted or restart it to recreate the record in the database.: nova.exception.ServiceNotFound: Service 1 could not be found.
Dec 16 19:52:50 srv2238372 nova-conductor[1625786]: ERROR nova.servicegroup.drivers.db [-] The services table record for the nova-conductor service on host srv2238372 is gone. You either need to stop this service if it should be deleted or restart it to recreate the record in the database.: nova.exception.ServiceNotFound: Service 1 could not be found.
Dec 16 19:52:57 srv2238372 nova-conductor[1625789]: ERROR nova.servicegroup.drivers.db [-] The services table record for the nova-conductor service on host srv2238372 is gone. You either need to stop this service if it should be deleted or restart it to recreate the record in the database.: nova.exception.ServiceNotFound: Service 1 could not be found.
Dec 16 19:53:00 srv2238372 nova-conductor[1625786]: ERROR nova.servicegroup.drivers.db [-] The services table record for the nova-conductor service on host srv2238372 is gone. You either need to stop this service if it should be deleted or restart it to recreate the record in the database.: nova.exception.ServiceNotFound: Service 1 could not be found.
Dec 16 19:53:07 srv2238372 nova-conductor[1625789]: ERROR nova.servicegroup.drivers.db [-] The services table record for the nova-conductor service on host srv2238372 is gone. You either need to stop this service if it should be deleted or restart it to recreate the record in the database.: nova.exception.ServiceNotFound: Service 1 could not be found.
Dec 16 19:53:10 srv2238372 nova-conductor[1625786]: ERROR nova.servicegroup.drivers.db [-] The services table record for the nova-conductor service on host srv2238372 is gone. You either need to stop this service if it should be deleted or restart it to recreate the record in the database.: nova.exception.ServiceNotFound: Service 1 could not be found.
Dec 16 19:53:17 srv2238372 nova-conductor[1625789]: ERROR nova.servicegroup.drivers.db [-] The services table record for the nova-conductor service on host srv2238372 is gone. You either need to stop this service if it should be deleted or restart it to recreate the record in the database.: nova.exception.ServiceNotFound: Service 1 could not be found.
Dec 16 19:53:20 srv2238372 nova-conductor[1625786]: ERROR nova.servicegroup.drivers.db [-] The services table record for the nova-conductor service on host srv2238372 is gone. You either need to stop this service if it should be deleted or restart it to recreate the record in the database.: nova.exception.ServiceNotFound: Service 1 could not be found.
Dec 16 19:53:27 srv2238372 nova-conductor[1625789]: ERROR nova.servicegroup.drivers.db [-] The services table record for the nova-conductor service on host srv2238372 is gone. You either need to stop this service if it should be deleted or restart it to recreate the record in the database.: nova.exception.ServiceNotFound: Service 1 could not be found.
Dec 16 19:53:30 srv2238372 nova-conductor[1625786]: ERROR nova.servicegroup.drivers.db [-] The services table record for the nova-conductor service on host srv2238372 is gone. You either need to stop this service if it should be deleted or restart it to recreate the record in the database.: nova.exception.ServiceNotFound: Service 1 could not be found.
Dec 16 19:53:37 srv2238372 nova-conductor[1625789]: ERROR nova.servicegroup.drivers.db [-] The services table record for the nova-conductor service on host srv2238372 is gone. You either need to stop this service if it should be deleted or restart it to recreate the record in the database.: nova.exception.ServiceNotFound: Service 1 could not be found.
Dec 16 19:53:40 srv2238372 nova-conductor[1625786]: ERROR nova.servicegroup.drivers.db [-] The services table record for the nova-conductor service on host srv2238372 is gone. You either need to stop this service if it should be deleted or restart it to recreate the record in the database.: nova.exception.ServiceNotFound: Service 1 could not be found.
Dec 16 19:53:47 srv2238372 nova-conductor[1625789]: ERROR nova.servicegroup.drivers.db [-] The services table record for the nova-conductor service on host srv2238372 is gone. You either need to stop this service if it should be deleted or restart it to recreate the record in the database.: nova.exception.ServiceNotFound: Service 1 could not be found.
Dec 16 19:53:50 srv2238372 nova-conductor[1625786]: ERROR nova.servicegroup.drivers.db [-] The services table record for the nova-conductor service on host srv2238372 is gone. You either need to stop this service if it should be deleted or restart it to recreate the record in the database.: nova.exception.ServiceNotFound: Service 1 could not be found.
Dec 16 19:53:57 srv2238372 nova-conductor[1625789]: ERROR nova.servicegroup.drivers.db [-] The services table record for the nova-conductor service on host srv2238372 is gone. You either need to stop this service if it should be deleted or restart it to recreate the record in the database.: nova.exception.ServiceNotFound: Service 1 could not be found.
Dec 16 19:54:00 srv2238372 nova-conductor[1625786]: ERROR nova.servicegroup.drivers.db [-] The services table record for the nova-conductor service on host srv2238372 is gone. You either need to stop this service if it should be deleted or restart it to recreate the record in the database.: nova.exception.ServiceNotFound: Service 1 could not be found.
Dec 16 19:54:07 srv2238372 nova-conductor[1625789]: ERROR nova.servicegroup.drivers.db [-] The services table record for the nova-conductor service on host srv2238372 is gone. You either need to stop this service if it should be deleted or restart it to recreate the record in the database.: nova.exception.ServiceNotFound: Service 1 could not be found.
Dec 16 19:54:10 srv2238372 nova-conductor[1625786]: ERROR nova.servicegroup.drivers.db [-] The services table record for the nova-conductor service on host srv2238372 is gone. You either need to stop this service if it should be deleted or restart it to recreate the record in the database.: nova.exception.ServiceNotFound: Service 1 could not be found.
Dec 16 19:54:17 srv2238372 nova-conductor[1625789]: ERROR nova.servicegroup.drivers.db [-] The services table record for the nova-conductor service on host srv2238372 is gone. You either need to stop this service if it should be deleted or restart it to recreate the record in the database.: nova.exception.ServiceNotFound: Service 1 could not be found.
Dec 16 19:54:20 srv2238372 nova-conductor[1625786]: ERROR nova.servicegroup.drivers.db [-] The services table record for the nova-conductor service on host srv2238372 is gone. You either need to stop this service if it should be deleted or restart it to recreate the record in the database.: nova.exception.ServiceNotFound: Service 1 could not be found.
Dec 16 19:54:27 srv2238372 nova-conductor[1625789]: ERROR nova.servicegroup.drivers.db [-] The services table record for the nova-conductor service on host srv2238372 is gone. You either need to stop this service if it should be deleted or restart it to recreate the record in the database.: nova.exception.ServiceNotFound: Service 1 could not be found.
Dec 16 19:54:30 srv2238372 nova-conductor[1625786]: ERROR nova.servicegroup.drivers.db [-] The services table record for the nova-conductor service on host srv2238372 is gone. You either need to stop this service if it should be deleted or restart it to recreate the record in the database.: nova.exception.ServiceNotFound: Service 1 could not be found.
Dec 16 19:54:37 srv2238372 nova-conductor[1625789]: ERROR nova.servicegroup.drivers.db [-] The services table record for the nova-conductor service on host srv2238372 is gone. You either need to stop this service if it should be deleted or restart it to recreate the record in the database.: nova.exception.ServiceNotFound: Service 1 could not be found.
Dec 16 19:54:40 srv2238372 nova-conductor[1625786]: ERROR nova.servicegroup.drivers.db [-] The services table record for the nova-conductor service on host srv2238372 is gone. You either need to stop this service if it should be deleted or restart it to recreate the record in the database.: nova.exception.ServiceNotFound: Service 1 could not be found.
Dec 16 19:54:47 srv2238372 nova-conductor[1625789]: ERROR nova.servicegroup.drivers.db [-] The services table record for the nova-conductor service on host srv2238372 is gone. You either need to stop this service if it should be deleted or restart it to recreate the record in the database.: nova.exception.ServiceNotFound: Service 1 could not be found.
Dec 16 19:54:50 srv2238372 nova-conductor[1625786]: ERROR nova.servicegroup.drivers.db [-] The services table record for the nova-conductor service on host srv2238372 is gone. You either need to stop this service if it should be deleted or restart it to recreate the record in the database.: nova.exception.ServiceNotFound: Service 1 could not be found.
Dec 16 19:54:57 srv2238372 nova-conductor[1625789]: ERROR nova.servicegroup.drivers.db [-] The services table record for the nova-conductor service on host srv2238372 is gone. You either need to stop this service if it should be deleted or restart it to recreate the record in the database.: nova.exception.ServiceNotFound: Service 1 could not be found.
Dec 16 19:55:00 srv2238372 nova-conductor[1625786]: ERROR nova.servicegroup.drivers.db [-] The services table record for the nova-conductor service on host srv2238372 is gone. You either need to stop this service if it should be deleted or restart it to recreate the record in the database.: nova.exception.ServiceNotFound: Service 1 could not be found.
Dec 16 19:55:07 srv2238372 nova-conductor[1625789]: ERROR nova.servicegroup.drivers.db [-] The services table record for the nova-conductor service on host srv2238372 is gone. You either need to stop this service if it should be deleted or restart it to recreate the record in the database.: nova.exception.ServiceNotFound: Service 1 could not be found.
Dec 16 19:55:10 srv2238372 nova-conductor[1625786]: ERROR nova.servicegroup.drivers.db [-] The services table record for the nova-conductor service on host srv2238372 is gone. You either need to stop this service if it should be deleted or restart it to recreate the record in the database.: nova.exception.ServiceNotFound: Service 1 could not be found.
[devstack@n-cpu]
Dec 16 18:58:19 srv2238372 nova-compute[2186721]: ERROR oslo_service.backend._threading.service [None req-5571fddf-1f38-4a43-8037-20376dfc15ed None None] The service failed to start: nova.exception.InvalidConfiguration: My hypervisor has existing instances, but I appear to be a new service in this database. Possible database configuration error, refusing to start!
Dec 16 18:58:19 srv2238372 nova-compute[2186721]: ERROR oslo_service.backend._threading.service Traceback (most recent call last):
Dec 16 18:58:19 srv2238372 nova-compute[2186721]: ERROR oslo_service.backend._threading.service   File "/opt/stack/data/venv/lib/python3.14/site-packages/oslo_service/backend/_threading/service.py", line 416, in launch_service
Dec 16 18:58:19 srv2238372 nova-compute[2186721]: ERROR oslo_service.backend._threading.service     self.service.start()
Dec 16 18:58:19 srv2238372 nova-compute[2186721]: ERROR oslo_service.backend._threading.service     ~~~~~~~~~~~~~~~~~~^^
Dec 16 18:58:19 srv2238372 nova-compute[2186721]: ERROR oslo_service.backend._threading.service   File "/opt/stack/nova/nova/service.py", line 222, in start
Dec 16 18:58:19 srv2238372 nova-compute[2186721]: ERROR oslo_service.backend._threading.service     self.manager.init_host(self.service_ref)
Dec 16 18:58:19 srv2238372 nova-compute[2186721]: ERROR oslo_service.backend._threading.service     ~~~~~~~~~~~~~~~~~~~~~~^^^^^^^^^^^^^^^^^^
Dec 16 18:58:19 srv2238372 nova-compute[2186721]: ERROR oslo_service.backend._threading.service   File "/opt/stack/nova/nova/compute/manager.py", line 1598, in init_host
Dec 16 18:58:19 srv2238372 nova-compute[2186721]: ERROR oslo_service.backend._threading.service     self._sanity_check_new_host()
Dec 16 18:58:19 srv2238372 nova-compute[2186721]: ERROR oslo_service.backend._threading.service     ~~~~~~~~~~~~~~~~~~~~~~~~~~~^^
Dec 16 18:58:19 srv2238372 nova-compute[2186721]: ERROR oslo_service.backend._threading.service   File "/opt/stack/nova/nova/compute/manager.py", line 1548, in _sanity_check_new_host
Dec 16 18:58:19 srv2238372 nova-compute[2186721]: ERROR oslo_service.backend._threading.service     raise exception.InvalidConfiguration(
Dec 16 18:58:19 srv2238372 nova-compute[2186721]: ERROR oslo_service.backend._threading.service     ...<2 lines>...
Dec 16 18:58:19 srv2238372 nova-compute[2186721]: ERROR oslo_service.backend._threading.service         'configuration error, refusing to start!')
Dec 16 18:58:19 srv2238372 nova-compute[2186721]: ERROR oslo_service.backend._threading.service nova.exception.InvalidConfiguration: My hypervisor has existing instances, but I appear to be a new service in this database. Possible database configuration error, refusing to start!
Dec 16 18:58:19 srv2238372 nova-compute[2186721]: ERROR oslo_service.backend._threading.service 
Dec 16 18:58:19 srv2238372 nova-compute[2186721]: WARNING nova.service [None req-5571fddf-1f38-4a43-8037-20376dfc15ed None None] manager_shutdown_timeout (160) is higher than graceful_shutdown_timeout (5); the service may be killed before the manager finishes waiting.: nova.exception.InvalidConfiguration: My hypervisor has existing instances, but I appear to be a new service in this database. Possible database configuration error, refusing to start!
Dec 16 18:58:19 srv2238372 nova-compute[2186721]: INFO nova.manager [-] Graceful shutdown: all in-progress tasks finished. completed tasks: 0, failed tasks: 0
Dec 16 18:58:19 srv2238372 nova-compute[2186721]: WARNING nova.service [None req-5571fddf-1f38-4a43-8037-20376dfc15ed None None] nova-compute manager graceful shutdown did not complete within the 0 second, proceeding with service shutdown.: nova.exception.InvalidConfiguration: My hypervisor has existing instances, but I appear to be a new service in this database. Possible database configuration error, refusing to start!

## infrastructure


========== OPENSTACK SERVICE PROCESSES ==========
  apache2.service                                                                                   loaded    active   running The Apache HTTP Server
  devstack@c-api.service                                                                            loaded    active   running Devstack devstack@c-api.service
  devstack@c-sch.service                                                                            loaded    active   running Devstack devstack@c-sch.service
  devstack@c-vol.service                                                                            loaded    active   running Devstack devstack@c-vol.service
  devstack@dstat.service                                                                            loaded    active   running Devstack devstack@dstat.service
  devstack@etcd.service                                                                             loaded    active   running Devstack devstack@etcd.service
  devstack@g-api.service                                                                            loaded    active   running Devstack devstack@g-api.service
  devstack@keystone.service                                                                         loaded    active   running Devstack devstack@keystone.service
  devstack@n-api-meta.service                                                                       loaded    active   running Devstack devstack@n-api-meta.service
  devstack@n-api.service                                                                            loaded    active   running Devstack devstack@n-api.service
  devstack@n-cond-cell1.service                                                                     loaded    active   running Devstack devstack@n-cond-cell1.service
● devstack@n-cpu.service                                                                            loaded    failed   failed  Devstack devstack@n-cpu.service
  devstack@n-novnc-cell1.service                                                                    loaded    active   running Devstack devstack@n-novnc-cell1.service
  devstack@n-sch.service                                                                            loaded    active   running Devstack devstack@n-sch.service
  devstack@n-super-cond.service                                                                     loaded    active   running Devstack devstack@n-super-cond.service
  devstack@neutron-api.service                                                                      loaded    active   running Devstack devstack@neutron-api.service
  devstack@neutron-ovn-maintenance-worker.service                                                   loaded    active   running Devstack devstack@neutron-ovn-maintenance-worker.service
  devstack@neutron-periodic-workers.service                                                         loaded    active   running Devstack devstack@neutron-periodic-workers.service
  devstack@neutron-rpc-server.service                                                               loaded    active   running Devstack devstack@neutron-rpc-server.service
  devstack@placement-api.service                                                                    loaded    active   running Devstack devstack@placement-api.service
  devstack@q-ovn-agent.service                                                                      loaded    active   running Devstack devstack@q-ovn-agent.service
  libvirt-guests.service                                                                            loaded    active   exited  libvirt guests suspend/resume service
  libvirtd.service                                                                                  loaded    active   running libvirt legacy monolithic daemon
  mysql.service                                                                                     loaded    active   running MySQL Community Server
  netplan-ovs-cleanup.service                                                                       loaded    inactive dead    OpenVSwitch configuration for cleanup
  ovn-central.service                                                                               loaded    active   exited  Open Virtual Network central components
  ovn-controller-vtep.service                                                                       loaded    inactive dead    Open Virtual Network VTEP gateway controller daemon
  ovn-controller.service                                                                            loaded    active   running Open Virtual Network host control daemon
  ovn-host.service                                                                                  loaded    active   exited  Open Virtual Network host components
  ovn-northd.service                                                                                loaded    active   running Open Virtual Network central control daemon
  ovn-ovsdb-server-nb.service                                                                       loaded    active   running Open vSwitch database server for OVN Northbound database
  ovn-ovsdb-server-sb.service                                                                       loaded    active   running Open vSwitch database server for OVN Southbound database
  ovs-record-hostname.service                                                                       loaded    active   exited  Open vSwitch Record Hostname
  ovs-vswitchd.service                                                                              loaded    active   running Open vSwitch Forwarding Unit
  ovsdb-server.service                                                                              loaded    active   running Open vSwitch Database Unit
  rabbitmq-server.service                                                                           loaded    active   running RabbitMQ Messaging Server
  virtlockd.service                                                                                 loaded    active   running libvirt locking daemon
  virtlogd.service                                                                                  loaded    active   running libvirt logging daemon

$ systemctl show mariadb.service --no-pager -p LoadState -p ActiveState -p SubState -p Result
LoadState=not-found
ActiveState=inactive
SubState=dead
Result=success
[exit_code=0]

$ systemctl show mysql.service --no-pager -p LoadState -p ActiveState -p SubState -p Result
LoadState=loaded
ActiveState=active
SubState=running
Result=success
[exit_code=0]

$ systemctl show rabbitmq-server.service --no-pager -p LoadState -p ActiveState -p SubState -p Result
LoadState=loaded
ActiveState=active
SubState=running
Result=success
[exit_code=0]

========== OVN OVS ==========
ovs-vsctl installed
ovn-nbctl installed
ovn-sbctl installed

$ sudo ovs-vsctl show
2898d607-24a0-416b-a4b7-37a8ade3d0e6
    Manager "ptcp:6640:127.0.0.1"
        is_connected: true
    Bridge br-int
        fail_mode: secure
        datapath_type: system
        Port tap9bccf798-01
            Interface tap9bccf798-01
        Port br-int
            Interface br-int
                type: internal
        Port tap2c69d0ef-31
            Interface tap2c69d0ef-31
        Port patch-br-int-to-provnet-c95523c8-5614-4431-875a-dc8837876da0
            Interface patch-br-int-to-provnet-c95523c8-5614-4431-875a-dc8837876da0
                type: patch
                options: {peer=patch-provnet-c95523c8-5614-4431-875a-dc8837876da0-to-br-int}
    Bridge br-ex
        Port br-ex
            Interface br-ex
                type: internal
        Port patch-provnet-c95523c8-5614-4431-875a-dc8837876da0-to-br-int
            Interface patch-provnet-c95523c8-5614-4431-875a-dc8837876da0-to-br-int
                type: patch
                options: {peer=patch-br-int-to-provnet-c95523c8-5614-4431-875a-dc8837876da0}
    ovs_version: "3.7.1"
[exit_code=0]

$ sudo ovs-vsctl list-br
br-ex
br-int
[exit_code=0]

$ sudo ovn-nbctl show
switch 06264a26-6af3-40a6-9819-4ea6dc2b1dc7 (neutron-06264a26-6af3-40a6-9819-4ea6dc2b1dc7) (aka public)
    port a7ec5825-8f88-4831-b4a2-26bb06dc123f
        type: router
        router-port: lrp-a7ec5825-8f88-4831-b4a2-26bb06dc123f
    port provnet-c95523c8-5614-4431-875a-dc8837876da0
        type: localnet
        addresses: ["unknown"]
    port a9628394-a7e9-437c-a42b-02a3343da2a4
        type: localport
        addresses: ["fa:16:3e:75:26:e4"]
switch fb4424c2-583c-42bd-a25f-d4cc6d0cedcd (neutron-fb4424c2-583c-42bd-a25f-d4cc6d0cedcd) (aka private)
    port 5e33815d-d510-40dd-a401-f5e3667360bd
        type: localport
        addresses: ["fa:16:3e:76:59:b1 10.0.0.2 fdf3:7e1a:b2c9:0:f816:3eff:fe76:59b1"]
    port 10fb1582-6caf-45e5-9457-eebd664aef79
        type: router
        router-port: lrp-10fb1582-6caf-45e5-9457-eebd664aef79
    port 74228f81-9100-435b-8524-446240367a2a
        type: router
        router-port: lrp-74228f81-9100-435b-8524-446240367a2a
router bce77917-8a53-49b2-ab18-4eab3f62111b (neutron-edc21760-44ed-4732-8bdd-6ae45014eb1f) (aka router1)
    port lrp-10fb1582-6caf-45e5-9457-eebd664aef79
        mac: "fa:16:3e:5c:9d:02"
        ipv6-lla: "fe80::f816:3eff:fe5c:9d02"
        networks: ["fdf3:7e1a:b2c9::1/64"]
    port lrp-74228f81-9100-435b-8524-446240367a2a
        mac: "fa:16:3e:d4:ae:a4"
        ipv6-lla: "fe80::f816:3eff:fed4:aea4"
        networks: ["10.0.0.1/26"]
    port lrp-a7ec5825-8f88-4831-b4a2-26bb06dc123f
        mac: "fa:16:3e:c5:c3:e8"
        ipv6-lla: "fe80::f816:3eff:fec5:c3e8"
        networks: ["172.24.4.39/24", "2001:db8::1/64"]
    nat eaa2459a-f4df-43cd-ae3c-95ce4f5952ec
        external ip: "172.24.4.39"
        logical ip: "0.0.0.0/0"
        type: "snat"
[exit_code=0]

$ sudo ovn-sbctl show
Chassis "888dfb42-0701-4ba9-a68f-67442431cfb0"
    hostname: srv2238372
    Encap geneve
        ip: "179.67.230.27"
        options: {csum="true"}
    Port_Binding cr-lrp-a7ec5825-8f88-4831-b4a2-26bb06dc123f
[exit_code=0]

## kubernetes


========== KUBERNETES RUNTIMES ==========
kubeadm NOT_INSTALLED
kubectl=/opt/stack/bin/kubectl
kubelet NOT_INSTALLED
containerd=/usr/bin/containerd
crictl NOT_INSTALLED
ctr=/usr/bin/ctr
helm=/usr/local/bin/helm
k3s NOT_INSTALLED

$ kubectl config current-context
error: current-context is not set
[exit_code=1]

$ kubectl get nodes -o wide
E1216 19:55:12.759860 2192551 memcache.go:381] "Couldn't get current server API group list" err="Get \"http://localhost:8080/api?timeout=32s\": dial tcp [::1]:8080: connect: connection refused"
E1216 19:55:12.760402 2192551 memcache.go:381] "Couldn't get current server API group list" err="Get \"http://localhost:8080/api?timeout=32s\": dial tcp [::1]:8080: connect: connection refused"
E1216 19:55:12.761921 2192551 memcache.go:381] "Couldn't get current server API group list" err="Get \"http://localhost:8080/api?timeout=32s\": dial tcp [::1]:8080: connect: connection refused"
E1216 19:55:12.762181 2192551 memcache.go:381] "Couldn't get current server API group list" err="Get \"http://localhost:8080/api?timeout=32s\": dial tcp [::1]:8080: connect: connection refused"
E1216 19:55:12.763680 2192551 memcache.go:381] "Couldn't get current server API group list" err="Get \"http://localhost:8080/api?timeout=32s\": dial tcp [::1]:8080: connect: connection refused"
The connection to the server localhost:8080 was refused - did you specify the right host or port?
[exit_code=1]

$ kubectl get namespaces
E1216 19:55:12.808145 2192556 memcache.go:381] "Couldn't get current server API group list" err="Get \"http://localhost:8080/api?timeout=32s\": dial tcp [::1]:8080: connect: connection refused"
E1216 19:55:12.808509 2192556 memcache.go:381] "Couldn't get current server API group list" err="Get \"http://localhost:8080/api?timeout=32s\": dial tcp [::1]:8080: connect: connection refused"
E1216 19:55:12.810234 2192556 memcache.go:381] "Couldn't get current server API group list" err="Get \"http://localhost:8080/api?timeout=32s\": dial tcp [::1]:8080: connect: connection refused"
E1216 19:55:12.810663 2192556 memcache.go:381] "Couldn't get current server API group list" err="Get \"http://localhost:8080/api?timeout=32s\": dial tcp [::1]:8080: connect: connection refused"
E1216 19:55:12.811958 2192556 memcache.go:381] "Couldn't get current server API group list" err="Get \"http://localhost:8080/api?timeout=32s\": dial tcp [::1]:8080: connect: connection refused"
The connection to the server localhost:8080 was refused - did you specify the right host or port?
[exit_code=1]

$ kubectl get pods -A -o wide
E1216 19:55:12.856504 2192561 memcache.go:381] "Couldn't get current server API group list" err="Get \"http://localhost:8080/api?timeout=32s\": dial tcp [::1]:8080: connect: connection refused"
E1216 19:55:12.856898 2192561 memcache.go:381] "Couldn't get current server API group list" err="Get \"http://localhost:8080/api?timeout=32s\": dial tcp [::1]:8080: connect: connection refused"
E1216 19:55:12.858299 2192561 memcache.go:381] "Couldn't get current server API group list" err="Get \"http://localhost:8080/api?timeout=32s\": dial tcp [::1]:8080: connect: connection refused"
E1216 19:55:12.858578 2192561 memcache.go:381] "Couldn't get current server API group list" err="Get \"http://localhost:8080/api?timeout=32s\": dial tcp [::1]:8080: connect: connection refused"
E1216 19:55:12.860038 2192561 memcache.go:381] "Couldn't get current server API group list" err="Get \"http://localhost:8080/api?timeout=32s\": dial tcp [::1]:8080: connect: connection refused"
The connection to the server localhost:8080 was refused - did you specify the right host or port?
[exit_code=1]

$ kubectl get services -A -o wide
E1216 19:55:12.905807 2192566 memcache.go:381] "Couldn't get current server API group list" err="Get \"http://localhost:8080/api?timeout=32s\": dial tcp [::1]:8080: connect: connection refused"
E1216 19:55:12.906456 2192566 memcache.go:381] "Couldn't get current server API group list" err="Get \"http://localhost:8080/api?timeout=32s\": dial tcp [::1]:8080: connect: connection refused"
E1216 19:55:12.907826 2192566 memcache.go:381] "Couldn't get current server API group list" err="Get \"http://localhost:8080/api?timeout=32s\": dial tcp [::1]:8080: connect: connection refused"
E1216 19:55:12.908083 2192566 memcache.go:381] "Couldn't get current server API group list" err="Get \"http://localhost:8080/api?timeout=32s\": dial tcp [::1]:8080: connect: connection refused"
E1216 19:55:12.909487 2192566 memcache.go:381] "Couldn't get current server API group list" err="Get \"http://localhost:8080/api?timeout=32s\": dial tcp [::1]:8080: connect: connection refused"
The connection to the server localhost:8080 was refused - did you specify the right host or port?
[exit_code=1]

$ kubectl get deployments -A
E1216 19:55:12.954695 2192570 memcache.go:381] "Couldn't get current server API group list" err="Get \"http://localhost:8080/api?timeout=32s\": dial tcp [::1]:8080: connect: connection refused"
E1216 19:55:12.955037 2192570 memcache.go:381] "Couldn't get current server API group list" err="Get \"http://localhost:8080/api?timeout=32s\": dial tcp [::1]:8080: connect: connection refused"
E1216 19:55:12.956196 2192570 memcache.go:381] "Couldn't get current server API group list" err="Get \"http://localhost:8080/api?timeout=32s\": dial tcp [::1]:8080: connect: connection refused"
E1216 19:55:12.956480 2192570 memcache.go:381] "Couldn't get current server API group list" err="Get \"http://localhost:8080/api?timeout=32s\": dial tcp [::1]:8080: connect: connection refused"
E1216 19:55:12.958018 2192570 memcache.go:381] "Couldn't get current server API group list" err="Get \"http://localhost:8080/api?timeout=32s\": dial tcp [::1]:8080: connect: connection refused"
The connection to the server localhost:8080 was refused - did you specify the right host or port?
[exit_code=1]

$ kubectl get storageclass
E1216 19:55:13.001018 2192576 memcache.go:381] "Couldn't get current server API group list" err="Get \"http://localhost:8080/api?timeout=32s\": dial tcp [::1]:8080: connect: connection refused"
E1216 19:55:13.001510 2192576 memcache.go:381] "Couldn't get current server API group list" err="Get \"http://localhost:8080/api?timeout=32s\": dial tcp [::1]:8080: connect: connection refused"
E1216 19:55:13.003078 2192576 memcache.go:381] "Couldn't get current server API group list" err="Get \"http://localhost:8080/api?timeout=32s\": dial tcp [::1]:8080: connect: connection refused"
E1216 19:55:13.003416 2192576 memcache.go:381] "Couldn't get current server API group list" err="Get \"http://localhost:8080/api?timeout=32s\": dial tcp [::1]:8080: connect: connection refused"
E1216 19:55:13.004945 2192576 memcache.go:381] "Couldn't get current server API group list" err="Get \"http://localhost:8080/api?timeout=32s\": dial tcp [::1]:8080: connect: connection refused"
The connection to the server localhost:8080 was refused - did you specify the right host or port?
[exit_code=1]

$ sudo ctr version
Client:
  Version:  v2.4.3
  Revision: 4c315d1b6e22360ebab31214e9e4302f503988df
  Go version: go1.27.5

Server:
  Version:  v2.4.3
  Revision: 4c315d1b6e22360ebab31214e9e4302f503988df
  UUID: a435cc64-d07a-4bac-aad6-843ffd80cd65
[exit_code=0]

$ helm list -A
Error: Kubernetes cluster unreachable: Get "http://localhost:8080/version": dial tcp [::1]:8080: connect: connection refused
[exit_code=1]

$ systemctl show kubelet.service --no-pager -p LoadState -p ActiveState -p SubState -p Result
LoadState=not-found
ActiveState=inactive
SubState=dead
Result=success
[exit_code=0]

$ systemctl show containerd.service --no-pager -p LoadState -p ActiveState -p SubState -p Result
LoadState=loaded
ActiveState=active
SubState=running
Result=success
[exit_code=0]

$ systemctl show k3s.service --no-pager -p LoadState -p ActiveState -p SubState -p Result
LoadState=not-found
ActiveState=inactive
SubState=dead
Result=success
[exit_code=0]

## telecom


========== TELECOM OPEN5GS ==========
open5gs-mmed NOT_INSTALLED
open5gs-amfd NOT_INSTALLED
open5gs-smfd NOT_INSTALLED
open5gs-upfd NOT_INSTALLED
mongosh NOT_INSTALLED
  dracut-shutdown.service                                                                           loaded    active   exited  Restore /run/initramfs on shutdown
● mkinitcpio-generate-shutdown-ramfs.service                                                        not-found inactive dead    mkinitcpio-generate-shutdown-ramfs.service
  plymouth-switch-root-initramfs.service                                                            loaded    inactive dead    Tell Plymouth To Jump To initramfs

$ ss -lntup
Netid State  Recv-Q Send-Q  Local Address:Port  Peer Address:PortProcess                                                                                                      
udp   UNCONN 0      0          127.0.0.54:53         0.0.0.0:*                                                                                                                
udp   UNCONN 0      0       127.0.0.53%lo:53         0.0.0.0:*                                                                                                                
udp   UNCONN 0      0       192.168.122.1:53         0.0.0.0:*                                                                                                                
udp   UNCONN 0      0      0.0.0.0%virbr0:67         0.0.0.0:*                                                                                                                
udp   UNCONN 0      0           127.0.0.1:323        0.0.0.0:*                                                                                                                
udp   UNCONN 0      0           127.0.0.1:1721       0.0.0.0:*                                                                                                                
udp   UNCONN 0      0               [::1]:323           [::]:*                                                                                                                
tcp   LISTEN 0      70          127.0.0.1:33060      0.0.0.0:*                                                                                                                
tcp   LISTEN 0      100         127.0.0.1:45099      0.0.0.0:*    users:(("uWSGIWorker2Cor",pid=1625370,fd=4),("uWSGIWorker1Cor",pid=1625369,fd=4),("uwsgi",pid=1625364,fd=4))
tcp   LISTEN 0      100           0.0.0.0:6080       0.0.0.0:*    users:(("nova-novncproxy",pid=2039400,fd=4))                                                                
tcp   LISTEN 0      5           127.0.0.1:4330       0.0.0.0:*                                                                                                                
tcp   LISTEN 0      128           0.0.0.0:25672      0.0.0.0:*                                                                                                                
tcp   LISTEN 0      4096    127.0.0.53%lo:53         0.0.0.0:*                                                                                                                
tcp   LISTEN 0      100           0.0.0.0:8775       0.0.0.0:*    users:(("uwsgi",pid=1625371,fd=5),("uwsgi",pid=1625364,fd=5))                                               
tcp   LISTEN 0      4096    179.67.230.27:2379       0.0.0.0:*                                                                                                                
tcp   LISTEN 0      4096          0.0.0.0:22         0.0.0.0:*                                                                                                                
tcp   LISTEN 0      4096       127.0.0.54:53         0.0.0.0:*                                                                                                                
tcp   LISTEN 0      32      192.168.122.1:53         0.0.0.0:*                                                                                                                
tcp   LISTEN 0      64          127.0.0.1:6640       0.0.0.0:*                                                                                                                
tcp   LISTEN 0      1024          0.0.0.0:3306       0.0.0.0:*                                                                                                                
tcp   LISTEN 0      1024        127.0.0.1:11211      0.0.0.0:*                                                                                                                
tcp   LISTEN 0      5           127.0.0.1:44321      0.0.0.0:*                                                                                                                
tcp   LISTEN 0      4096        127.0.0.1:65529      0.0.0.0:*                                                                                                                
tcp   LISTEN 0      100         127.0.0.1:60998      0.0.0.0:*    users:(("uWSGIWorker2Cor",pid=1917856,fd=4),("uWSGIWorker1Cor",pid=1917855,fd=4),("uwsgi",pid=1917852,fd=4))
tcp   LISTEN 0      64            0.0.0.0:6642       0.0.0.0:*                                                                                                                
tcp   LISTEN 0      64            0.0.0.0:6641       0.0.0.0:*                                                                                                                
tcp   LISTEN 0      128                 *:5672             *:*                                                                                                                
tcp   LISTEN 0      5               [::1]:44321         [::]:*                                                                                                                
tcp   LISTEN 0      4096                *:9090             *:*                                                                                                                
tcp   LISTEN 0      511                 *:80               *:*                                                                                                                
tcp   LISTEN 0      4096             [::]:22            [::]:*                                                                                                                
tcp   LISTEN 0      1024            [::1]:11211         [::]:*                                                                                                                
tcp   LISTEN 0      4096                *:4369             *:*                                                                                                                
tcp   LISTEN 0      5               [::1]:4330          [::]:*                                                                                                                
tcp   LISTEN 0      4096                *:2380             *:*                                                                                                                
[exit_code=0]
[/opt/telecom]
/opt/telecom/open5gs-source NOT_FOUND
/root/lte4g-lab NOT_FOUND

## monitoring


========== MONITORING ==========
prometheus NOT_INSTALLED
promtool NOT_INSTALLED
grafana-server NOT_INSTALLED

$ systemctl show prometheus.service --no-pager -p LoadState -p ActiveState -p SubState -p Result
LoadState=not-found
ActiveState=inactive
SubState=dead
Result=success
[exit_code=0]

$ systemctl show grafana-server.service --no-pager -p LoadState -p ActiveState -p SubState -p Result
LoadState=not-found
ActiveState=inactive
SubState=dead
Result=success
[exit_code=0]

## project


========== PROJECT GIT STATE ==========
vm-review-20261216
commit=a06003b1287251d223e795a9a11b4d2feaf2ed46
subject=Harden diagnostic command handling and process privacy
author_date=2026-12-16T22:51:18+03:00
## vm-review-20261216...github/vm-review-20261216
?? husam-user-data.yaml
?? inc/python.before-venv-python-fix
?? local.conf.backup-20261214-140102
?? local.conf.backup-20261214-185548
?? local.conf.backup-20261214-190049
?? local.conf.before-db-sync
?? local.conf.before-heat-magnum-20261214-141220
?? local.conf.before-plugins-20261214-191712
?? local.conf.before-qemu-tcg
?? local.conf.before-reinstall
github	https://github.com/ameryhusam/devstack.git (fetch)
github	https://github.com/ameryhusam/devstack.git (push)
origin	https://opendev.org/openstack/devstack (fetch)
origin	https://opendev.org/openstack/devstack (push)

========== BACKUP FILE INVENTORY - METADATA ONLY ==========
2026-12-07T00:58 5545 /var/backups/alternatives.tar.3.gz
2026-12-10T01:09 5663 /var/backups/alternatives.tar.1.gz
2026-12-04T14:55 2306 /var/backups/alternatives.tar.4.gz
2026-12-11T00:53 81920 /var/backups/alternatives.tar.0
2026-12-09T01:42 5658 /var/backups/alternatives.tar.2.gz

Safety: read-only collection. No database writes, service restarts, cloud resource changes, or guest disk modifications.
Privacy: report includes host metadata, resource IDs, IP/MAC addresses and file paths. Review before uploading.
