#!/usr/bin/env python3
"""A name server on 127.0.0.1:53 for check/net.sh. Some of its answers are wrong on purpose."""
import socket, struct, threading

A, C, P, Q = 1, 5, 12, 28
Z = {'one.test': [(A, '10.1.1.1')], 'both.test': [(A, '127.0.0.5'), (A, '127.0.0.6'), (Q, '::1')], 'alias.test': [(C, 'one.test')], 'short.search.test': [(A, '10.2.2.2')], 'only4.test': [(A, '127.0.0.9')],
     'a.b.c.only4.test': [(A, '127.0.0.8')], 'upper.test': [(A, '10.3.3.3')], '7.8.9.10.in-addr.arpa': [(P, 'back.test')], 'big.test': [(A, f'10.4.{i}.1') for i in range(20)], 'trunc.test': [(A, f'10.5.{i}.1') for i in range(20)], 'wide.test': [(A, '10.6.0.0')], 'other.test': [(A, '10.7.7.7')]}
def name(n): return b''.join(bytes([len(x)]) + x.encode() for x in n.strip('.').split('.')) + b'\0'
def reply(q, tcp):
    i, labels = 12, []
    while q[i]: labels.append(q[i + 1:i + 1 + q[i]].decode()); i += q[i] + 1
    n, k = '.'.join(labels).lower(), struct.unpack('>H', q[i + 1:i + 3])[0]
    ques, qid = q[12:i + 5], q[:2]
    head = lambda c, f=0x8180: qid + struct.pack('>HHHHH', f, 1, c, 0, 0) + ques
    if n == 'loop.test': return head(1) + b'\xc0' + bytes([len(head(1))]) + struct.pack('>HHIH', 1, 1, 60, 4) + b'\x01\x02\x03\x04'
    if n == 'badptr.test': return head(1) + b'\xff\xff' + struct.pack('>HHIH', 1, 1, 60, 4) + b'\x01\x02\x03\x04'
    if n == 'wide.test': rows = [(A, f'10.6.{i // 250}.{i % 250}') for i in range(300)]
    if n == 'evil.test' and k == A: return head(1) + b'\xc0\x0c' + struct.pack('>HHIH', 1, 1, 60, 400) + b'\x01\x02\x03\x04'
    rr = b''; c = 0; own = b'\xc0\x0c'; rows = Z.get(n)
    if rows is None: return head(0, 0x8183)
    if rows[0][0] == C: rr += own + struct.pack('>HHIH', C, 1, 60, len(name(rows[0][1]))) + name(rows[0][1]); own = name(rows[0][1]); rows = Z[rows[0][1]]; c = 1
    for t, d in rows:
        if t == k: b = socket.inet_aton(d) if t == A else socket.inet_pton(socket.AF_INET6, d) if t == Q else name(d); rr += own + struct.pack('>HHIH', t, 1, 60, len(b)) + b; c += 1
    if n == 'wide.test' and not tcp: return head(0, 0x8380)
    if n == 'trunc.test' and not tcp and k == A: return head(1, 0x8380) + rr[:16]
    return head(c) + rr
def udp():
    u = socket.socket(socket.AF_INET, socket.SOCK_DGRAM); u.bind(('127.0.0.1', 53))
    while 1:
        q, a = u.recvfrom(4096)
        if b'\x07wrongid' in q: u.sendto(bytes([q[0] ^ 1]) + reply(q.replace(b'\x07wrongid', b'\x03one'), 0)[1:], a); u.sendto(reply(q, 0), a); continue
        if b'\x05other' in q: u.sendto(reply(q.replace(b'\x05other', b'\x05wide2'), 0), a)  # an answer to another question first
        # a long question is told to come again over TCP
        if len(q) > 500: u.sendto(q[:2] + struct.pack('>HHHHH', 0x8380, 1, 0, 0, 0) + q[12:q.index(b'\0', 12) + 5], a); continue
        u.sendto(reply(q, 0), a)
def tcp():
    t = socket.create_server(('127.0.0.1', 53))
    while 1:
        c, _ = t.accept(); n = struct.unpack('>H', c.recv(2, socket.MSG_WAITALL))[0]; q = c.recv(n, socket.MSG_WAITALL); r = reply(q, 1);
        if len(q) != n: c.close(); continue
        c.sendall(struct.pack('>H', len(r)) + r); c.close()
threading.Thread(target=udp, daemon=True).start(); print('ready', flush=True); tcp()
