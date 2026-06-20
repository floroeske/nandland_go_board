import os
import socket
import time

# os.system("arp -s 192.168.1.100 e86a64e7e830")

s = socket.socket(socket.AF_INET, socket.SOCK_DGRAM)

pattern = [ b'\x01', b'\x02', b'\x04', b'\x08', b'\x04', b'\x02', b'\x01']

for l in range(100):
    for i in pattern:
        print(i)
        s.sendto(i, ('192.168.1.100', 17767))
        time.sleep(0.07)
