
#  user "svc-vcf-bck" dans le groupe "sftpbackup"


#create sftp dir
mkdir /sftp


# VOLULE DISQUE
FAIRE Un MOUNT SUR /sftp


# Create the sftpbackup  group
sudo groupadd sftpbackup 

# Create the user (replace 'svc-vcf-bck' with your desired username)
sudo useradd -g sftpbackup  -s /sbin/nologin  -m svc-vcf-bck

# Set the user's password
sudo passwd svc-vcf-bck
   >> MANUAL


# Create the base chroot folder and backups subdirectory
sudo mkdir -p /sftp/svc-vcf-bck/
sudo mkdir -p /sftp/svc-vcf-bck/backups

# Set root ownership on the base chroot directories (mandatory for chroot to work)
sudo chown root:root /sftp 
sudo chmod 755 /sftp 
sudo chown root:root /sftp/svc-vcf-bck
sudo chmod 755 /sftp/svc-vcf-bck

# Give the SFTP user ownership of the backups directory
sudo chown svc-vcf-bck:sftpbackup  /sftp/svc-vcf-bck/backups
sudo chmod 755 /sftp/svc-vcf-bck/backups

# on backup l'ancien sshd_config
cp /etc/ssh/sshd_config /etc/ssh/sshd_config.bak

# Edit et APPEND le sshd_config
vi /etc/ssh/sshd_config
   >> MANUAL

# --- VCF backup target crypto (must stay above any Match block) ---
KexAlgorithms ecdh-sha2-nistp256,ecdh-sha2-nistp384,ecdh-sha2-nistp521,diffie-hellman-group-exchange-sha256,curve25519-sha256
MACs hmac-sha2-256,hmac-sha2-256-etm@openssh.com,hmac-sha1
Ciphers aes256-ctr,aes256-gcm@openssh.com,chacha20-poly1305@openssh.com
HostKeyAlgorithms rsa-sha2-512,rsa-sha2-256,ecdsa-sha2-nistp256,ssh-ed25519

Subsystem sftp internal-sftp

Match Group sftpbackup
   ChrootDirectory /sftp/%u
   ForceCommand internal-sftp
   AllowTcpForwarding no
   X11Forwarding no
   PasswordAuthentication yes



sudo sshd -t
sudo systemctl enable sshd
sudo systemctl restart sshd



# Allow SSH through firewalld
sudo firewall-cmd --permanent --add-service=ssh
sudo firewall-cmd --reload

# Set SELinux context for the backups directory
sudo semanage fcontext -a -t public_content_rw_t "/sftp/svc-vcf-bck/backups(/.*)?"
sudo restorecon -Rv /sftp




