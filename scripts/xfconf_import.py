#!/usr/bin/env python3
"""Importa un fichero XML de canal xfconf usando xfconf-query.

Uso: xfconf_import.py <canal> <fichero.xml>

Recorre los <property> anidados del canal y vuelca cada valor con
xfconf-query -n. Tipos soportados: string, bool, int, uint, double,
array (de <value type="...">) y empty (solo contenedor).
En cadenas sustituye /home/usuario/ por el HOME real.
"""
import os
import subprocess
import sys
import xml.etree.ElementTree as ET

HOME = os.path.expanduser('~')
HOMEDIR = HOME.rstrip('/') + '/'


def fix(val):
    return val.replace('/home/usuario/', HOMEDIR)


def run(args):
    r = subprocess.run(args, capture_output=True, text=True)
    if r.returncode != 0:
        raise SystemExit('xfconf-query fallo: %s -> %s' % (' '.join(args), r.stderr.strip()))


def set_scalar(channel, path, typ, val):
    if typ == 'string':
        val = fix(val)
    run(['xfconf-query', '-c', channel, '-p', path, '-n', '-t', typ, '-s', val])


def set_array(channel, path, values):
    args = ['xfconf-query', '-c', channel, '-p', path, '-n', '-a']
    for typ, val in values:
        if typ == 'string':
            val = fix(val)
        args += ['-t', typ, '-s', val]
    run(args)


def walk(channel, node, prefix):
    for prop in node.findall('property'):
        name = prop.get('name')
        typ = prop.get('type')
        path = '%s/%s' % (prefix, name) if prefix else '/%s' % name
        if typ == 'array':
            vals = [(v.get('type'), v.get('value', '')) for v in prop.findall('value')]
            if vals:
                set_array(channel, path, vals)
        elif typ != 'empty':
            set_scalar(channel, path, typ, prop.get('value', ''))
        walk(channel, prop, path)


def main():
    if len(sys.argv) != 3:
        raise SystemExit(__doc__)
    channel, xmlfile = sys.argv[1], sys.argv[2]
    root = ET.parse(xmlfile).getroot()
    walk(channel, root, '')
    print('%s <- %s' % (channel, xmlfile))


if __name__ == '__main__':
    main()
