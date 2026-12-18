#!/usr/bin/env python3
"""Importa un fichero XML de canal xfconf usando xfconf-query.

Uso: xfconf_import.py <canal> <fichero.xml> [--dry-run]

Recorre los <property> anidados del canal y vuelca cada valor con
xfconf-query -n. Tipos soportados: string, bool, int, uint, double,
array (de <value type="...">) y empty (solo contenedor).
En cadenas sustituye /home/usuario/ por el HOME real.
Con --dry-run imprime los comandos sin ejecutarlos.
"""
import os
import shlex
import subprocess
import sys
import xml.etree.ElementTree as ET

HOME = os.path.expanduser('~')
HOMEDIR = HOME.rstrip('/') + '/'


def fix(val):
    return val.replace('/home/usuario/', HOMEDIR)


def run(args, dry):
    if dry:
        print('    [dry-run] ' + ' '.join(shlex.quote(a) for a in args))
        return
    r = subprocess.run(args, capture_output=True, text=True)
    if r.returncode != 0:
        raise SystemExit('xfconf-query fallo: %s -> %s' % (' '.join(args), r.stderr.strip()))


def set_scalar(channel, path, typ, val, dry):
    if typ == 'string':
        val = fix(val)
    run(['xfconf-query', '-c', channel, '-p', path, '-n', '-t', typ, '-s', val], dry)


def set_array(channel, path, values, dry):
    args = ['xfconf-query', '-c', channel, '-p', path, '-n', '-a']
    for typ, val in values:
        if typ == 'string':
            val = fix(val)
        args += ['-t', typ, '-s', val]
    run(args, dry)


def walk(channel, node, prefix, dry):
    for prop in node.findall('property'):
        name = prop.get('name')
        typ = prop.get('type')
        path = '%s/%s' % (prefix, name) if prefix else '/%s' % name
        if typ == 'array':
            vals = [(v.get('type'), v.get('value', '')) for v in prop.findall('value')]
            if vals:
                set_array(channel, path, vals, dry)
        elif typ != 'empty':
            set_scalar(channel, path, typ, prop.get('value', ''), dry)
        walk(channel, prop, path, dry)


def main():
    argv = sys.argv[1:]
    dry = '--dry-run' in argv
    argv = [a for a in argv if a != '--dry-run']
    if len(argv) != 2:
        raise SystemExit(__doc__)
    channel, xmlfile = argv
    root = ET.parse(xmlfile).getroot()
    walk(channel, root, '', dry)
    print('%s <- %s%s' % (channel, xmlfile, ' (dry-run)' if dry else ''))


if __name__ == '__main__':
    main()
