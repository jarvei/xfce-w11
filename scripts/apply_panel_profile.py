#!/usr/bin/env python3
"""Aplica un config.txt de xfce4-panel-profiles al canal xfce4-panel via xfconf-query.

Uso: python3 apply_panel_profile.py <ruta>/config.txt
Formato de entrada (xfce4-panel-profiles): una linea por propiedad:
  /paneles/panel-1/length 78.257686676427525
  /plugins/plugin-1 'systray'
  /plugins/plugin-16/display-name uint32 1
  /panels/panel-1/background-rgba [<0.0>, <0.0>, <0.0>, <0.93>]
  /panels/panel-1/plugin-ids [<44>, <54>, <43>]
  /plugins/plugin-1/hidden-items [<'zoom'>, <'blueman'>]

Antes de aplicarlo, copia previa del xml del canal:
  cp -a ~/.config/xfce4/xfconf/xfce-perchannel-xml/xfce4-panel.xml{,.bak-<stamp>}
Despues: xfce4-panel -r
"""
import re
import subprocess
import sys


def parse_value(raw):
    raw = raw.strip()
    if raw.startswith('[') and raw.endswith(']'):
        inner = raw[1:-1].strip()
        if not inner:
            return ('empty-array', [])
        items = re.findall(r"<('(?:[^'\\]|\\.)*'|[^>]*)>", inner)
        vals = []
        kind = 'int'
        for it in items:
            if it.startswith("'") and it.endswith("'"):
                kind = 'string'
                vals.append(it[1:-1])
            elif '.' in it or 'e' in it.lower():
                if kind != 'string':
                    kind = 'double'
                vals.append(it)
            else:
                vals.append(it)
        if kind == 'double':
            vals = [str(float(v)) for v in vals]
        return ('array', (kind, vals))
    if raw.startswith("'") and raw.endswith("'"):
        return ('string', raw[1:-1])
    if raw == 'true':
        return ('bool', 'true')
    if raw == 'false':
        return ('bool', 'false')
    if raw.startswith('uint32 '):
        return ('uint', raw.split(None, 1)[1])
    if raw.startswith('int32 '):
        return ('int', raw.split(None, 1)[1])
    if re.fullmatch(r'-?\d+', raw):
        return ('int', raw)
    if re.fullmatch(r'-?\d*\.\d+(?:[eE][-+]?\d+)?', raw):
        return ('double', raw)
    raise ValueError('valor no reconocido: %r' % raw)


def run(args):
    r = subprocess.run(args, capture_output=True, text=True)
    if r.returncode != 0:
        print('ERR', ' '.join(args), '->', r.stderr.strip())
        return False
    return True


def main(path):
    ok = bad = 0
    with open(path, encoding='utf-8') as f:
        for line in f:
            line = line.rstrip('\n')
            if not line.strip():
                continue
            prop, _, raw = line.partition(' ')
            kind, val = parse_value(raw)
            base = ['xfconf-query', '-c', 'xfce4-panel', '-p', prop, '-n']
            if kind == 'array':
                etype, vals = val
                if not vals:
                    args = base + ['-a', '-t', etype, '-s', '']
                else:
                    args = base + ['-a']
                    for v in vals:
                        args += ['-t', etype, '-s', v]
            elif kind == 'empty-array':
                args = base + ['-a', '-t', 'string', '-s', '']
            else:
                args = base + ['-t', kind, '-s', val]
            if run(args):
                ok += 1
            else:
                bad += 1
    print(f'ok={ok} bad={bad}')


if __name__ == '__main__':
    main(sys.argv[1])
