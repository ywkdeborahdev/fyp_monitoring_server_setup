# Use Ubuntu 22.04 as the base image
FROM ubuntu:22.04

# Set environment variables
ENV container=docker
ENV DEBIAN_FRONTEND=noninteractive

# Install dependencies: systemd, ssh, and jq (for your script)
RUN apt-get update && \
    apt-get install -y --no-install-recommends \
    systemd \
    systemd-sysv \
    openssh-server \
    curl \
    jq && \
    apt-get clean && \
    rm -rf /var/lib/apt/lists/* /tmp/* /var/tmp/*

# Set a root password (IMPORTANT: Change "password" to a secure password in a real environment)
RUN echo "root:password" | chpasswd

# Configure SSH to permit root login
RUN sed -i 's/#PermitRootLogin prohibit-password/PermitRootLogin yes/' /etc/ssh/sshd_config && \
    sed -i 's/#PasswordAuthentication yes/PasswordAuthentication yes/' /etc/ssh/sshd_config

# Stop systemd from cleaning up temp directories. This prevents systemd from
# terminating user processes when the user logs out of an SSH session.
RUN sed -i 's/^\(KillUserProcesses=\).*/\1no/' /etc/systemd/logind.conf

# --- New Steps to Run Your Script as a Service ---

# 1. Copy your monitoring script into the container
COPY monitor_ssh_journal.sh /root/monitor_ssh_journal.sh

# 2. Make the script executable
RUN chmod +x /root/monitor_ssh_journal.sh

# 3. Copy the new systemd service file into the systemd directory
COPY monitor-ssh.service /etc/systemd/system/monitor-ssh.service

# 4. Enable both the ssh service and your new monitoring service to start on boot
RUN systemctl enable ssh
RUN systemctl enable monitor-ssh.service

# --- End of New Steps ---

# Expose the SSH port
EXPOSE 22

# Set the main command to run systemd. This will be PID 1 and will
# start all the enabled services (like sshd and your script).
CMD ["/sbin/init"]