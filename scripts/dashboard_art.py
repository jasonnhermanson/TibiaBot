"""Render the dashboard's original vector emblems. Requires CairoSVG."""
from pathlib import Path
from cairosvg import svg2png

out = Path(__file__).resolve().parents[1]/'client/cavebot_1.4/dashboard/art'
out.mkdir(exist_ok=True)
def render(name, body, size=100):
    svg = f'<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 {size} {size}">{body}</svg>'
    svg2png(bytestring=svg.encode(), output_width=size*2, output_height=size*2, write_to=str(out/(name+'.png')))

roles = {
 'Paladin': ('#ffc665','#985020','M50 7L45 19H55ZM50 10V40M35 20Q50 29 65 20L50 36Z'),
 'Knight': ('#c0e7fc','#3a6089','M50 8L45 17L49 34H51L55 17ZM41 24H59'),
 'Rookstayer': ('#fc9a77','#a43d36','M41 14V20L44 23V32H56V23L59 20V14H55V18H52V14H48V18H45V14Z'),
 'Druid': ('#8fe8b5','#1b745e','M50 33Q31 23 51 10Q64 23 50 33ZM50 32V19'),
 'Sorcerer': ('#d7b4ff','#753a9c','M50 8L53 18L62 21L53 24L50 35L47 24L38 21L47 18Z')
}
for role,(light,dark,symbol) in roles.items():
    helmet=role in ('Paladin','Knight')
    face = ('M24 44L48 52L50 75L27 62ZM76 44L52 52L50 75L73 62Z' if helmet
            else 'M24 47L36 55L50 62L64 55L76 47L70 72L50 79L30 72Z')
    render(role,f'''
    <defs>
      <linearGradient id="silk" x2=".9" y2=".4"><stop stop-color="{light}"/><stop offset=".35" stop-color="{dark}"/><stop offset=".57" stop-color="{dark}"/><stop offset="1" stop-color="#101d2b"/></linearGradient>
      <linearGradient id="metal" x2=".3" y2="1"><stop stop-color="#fff6bc"/><stop offset=".5" stop-color="#cf9c53"/><stop offset="1" stop-color="#75441d"/></linearGradient>
    </defs>
    <path fill="#0b1724" stroke="url(#metal)" stroke-width="2" d="M50 2L95 20V53Q91 80 50 98Q9 80 5 53V20Z"/>
    <circle cx="50" cy="47" r="38" fill="{dark}" opacity=".45" stroke="{light}"/>
    <path d="M10 60L22 46L24 32L35 18L50 10L65 18L76 32L78 46L90 60L76 73L50 85L24 73Z" fill="url(#silk)" stroke="{light}"/>
    <path d="M26 41L50 30L74 41L71 60L50 76L29 60Z" fill="#081426"/>
    <path d="M32 43L46 47L41 49L34 47ZM68 43L54 47L59 49L66 47Z" fill="{light}"/>
    <path d="{face}" fill="url(#silk)" stroke="{light}"/>
    <path d="M18 48L25 34L50 24L75 34L82 48L50 33Z" fill="url(#metal)"/>
    <path d="M50 4L63 20L50 39L37 20Z" fill="#172031" stroke="#ebc17a"/>
    <path d="{symbol}" fill="{light}" stroke="{light}" stroke-width="1.4"/>
    <path d="M11 60L29 55L50 78L71 55L89 60L73 79L50 93L27 79Z" fill="url(#silk)" stroke="#fada94"/>
    <path d="M14 62L30 63L50 83L70 63L86 62L70 72L50 90L30 72Z" fill="url(#metal)"/>
    <path d="M50 73L57 82L50 93L43 82Z" fill="{light}" stroke="#182831"/>''')
icons=[
'M3 3H10V10H3ZM14 3H21V10H14ZM3 14H10V21H3ZM14 14H21V21H14Z',
'M3 3L8 4L21 21M14 19L19 14M21 3L16 4L3 21M5 14L10 19',
'M3 5L12 2L21 5V12Q20 19 12 22Q4 19 3 12ZM12 3V21',
'M12 2V7M12 17V22M2 12H7M17 12H22M20 12A8 8 0 1 1 4 12A8 8 0 1 1 20 12M11 12H13',
'M3 12L21 3L13 21L11 14Z',
'M3 7L12 3L21 7V17L12 21L3 17ZM3 7L12 11L21 7M12 11V21',
'M12 6Q7 3 2 5V19Q7 17 12 20Q17 17 22 19V5Q17 3 12 6V20',
'M3 21H22M6 17V11M12 17V4M18 17V8',
'M3 6H6M10 6H21M3 12H14M18 12H21M3 18H8M12 18H21M8 4V8M16 10V14M10 16V20',
'M4 21V9Q4 5 8 5H16Q20 5 20 9V21ZM9 5V2H15V5M8 21V13H16V21M8 9H16',
'M2 4H22V17H2ZM12 17V21M7 21H17']
for i,d in enumerate(icons,1):
    render(str(i),f'<path fill="none" stroke="#a3d7ca" stroke-width="1.8" stroke-linejoin="round" stroke-linecap="round" d="{d}"/>',24)
