# Writes glass FrameSvg files for the Plasma theme. usage: make.py <theme dir>
import os, sys
root = sys.argv[1]
def frame(alpha, r, margin):
    W = 40
    css = '<style type="text/css" id="current-color-scheme">.ColorScheme-Background{color:#0b2a45}</style>'
    def paint(d):
        return (f'<path d="{d}" class="ColorScheme-Background" fill="currentColor" fill-opacity="{alpha}"/>'
                f'<path d="{d}" fill="#ffffff" fill-opacity="0.05"/>')
    parts = {  # id: (x, y, path)
        'topleft': (0, 0, f'M0 {r}Q0 0 {r} 0V{r}Z'), 'top': (r, 0, f'M0 0H{W}V{r}H0Z'),
        'topright': (r+W, 0, f'M0 0Q{r} 0 {r} {r}H0Z'), 'left': (0, r, f'M0 0H{r}V{W}H0Z'),
        'center': (r, r, f'M0 0H{W}V{W}H0Z'), 'right': (r+W, r, f'M0 0H{r}V{W}H0Z'),
        'bottomleft': (0, r+W, f'M0 0H{r}V{r}Q0 {r} 0 0Z'), 'bottom': (r, r+W, f'M0 0H{W}V{r}H0Z'),
        'bottomright': (r+W, r+W, f'M0 0H{r}Q{r} {r} 0 {r}Z')}
    rim = {'topleft': f'M0.5 {r}Q0.5 0.5 {r} 0.5', 'top': f'M0 0.5H{W}', 'topright': f'M0 0.5Q{r-.5} 0.5 {r-.5} {r}',
           'left': f'M0.5 0V{W}', 'right': f'M{r-.5} 0V{W}', 'bottomleft': f'M0.5 0Q0.5 {r-.5} {r} {r-.5}',
           'bottom': f'M0 {r-.5}H{W}', 'bottomright': f'M{r-.5} 0Q{r-.5} {r-.5} 0 {r-.5}'}
    body = ''
    s = 2*r+W
    for k, (x, y, d) in parts.items():
        edge = f'<path d="{rim[k]}" fill="none" stroke="#bfefff" stroke-opacity="0.35"/>' if k in rim else ''
        body += f'<g id="{k}" transform="translate({x} {y})">{paint(d)}{edge}</g>'
    for k, (x, y, d) in parts.items():
        body += f'<g id="mask-{k}" transform="translate({x} {y+s+30})"><path d="{d}" fill="#000000"/></g>'
    for i, side in enumerate(['top', 'bottom', 'left', 'right']):
        body += f'<rect id="hint-{side}-margin" x="{i*12}" y="{2*r+W+4}" width="{margin}" height="{margin}" fill="none"/>'
    s = 2*r+W
    return f'<svg xmlns="http://www.w3.org/2000/svg" width="{s}" height="{2*s+40}">{css}{body}</svg>\n'
for name, args in {'widgets/panel-background': (0.16, 12, 3), 'dialogs/background': (0.34, 14, 10),
                   'widgets/tooltip': (0.55, 10, 8)}.items():
    for sub in ('', 'translucent/'):
        p = os.path.join(root, sub + name + '.svg')
        os.makedirs(os.path.dirname(p), exist_ok=True)
        open(p, 'w').write(frame(*args))
