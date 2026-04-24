# T1611 Challenge – Privileged Container Image
# Built with: docker build -t challenge-privesc .
FROM ubuntu:22.04
RUN apt-get update -y && apt-get install -y bash fdisk mount util-linux coreutils procps
RUN useradd -m -s /bin/bash ctfuser
RUN echo "ctfuser:ctf@123" | chpasswd
WORKDIR /home/ctfuser
COPY container_readme.txt /home/ctfuser/README.txt
RUN chown ctfuser:ctfuser /home/ctfuser/README.txt
USER ctfuser
CMD ["/bin/bash"]
