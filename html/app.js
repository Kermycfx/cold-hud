const $ = (id) => document.getElementById(id);
let settings = {};

const ARC = 440; // length of the gauge arc

function setText(id, value) {
    const el = $(id);
    if (el.textContent !== String(value)) el.textContent = value;
}

function chip(id, text) {
    const el = $(id);
    el.textContent = text || '';
    el.classList.toggle('hidden', !text);
}

function stat(id, value) {
    const el = $(id);
    if (value === undefined || value === null) return el.classList.add('hidden');
    el.classList.remove('hidden');
    el.style.setProperty('--v', value + '%');
    el.classList.toggle('low', value <= 20);
}

// GTA text colour codes (~r~ etc.) off head tags
const clean = (s) => (s || '').replace(/~[a-zA-Z]~/g, '').trim();

const handlers = {
    visible(show) { $('hud').classList.toggle('hidden', !show); },

    settings(s) {
        settings = s;
        document.documentElement.style.setProperty('--accent', s.accent || '#5ac8fa');
        $('server').classList.toggle('hidden', !s.showServerCard);
        $('status').classList.toggle('hidden', !s.showStatus);
        $('location').classList.toggle('hidden', !s.showLocation);
        if (!s.showSpeedo) $('speedo').classList.add('hidden');
    },

    profile(p) {
        setText('serverName', p.serverName || '');
        setText('playerId', p.id);
        if (p.logo) $('logo').src = p.logo;
        setText('discordName', p.discordName || p.name || '');
        $('avatar').classList.toggle('hidden', !p.avatar);
        if (p.avatar) $('avatar').src = p.avatar;
        chip('staff', p.staff);
    },

    job({ job, callsign }) {
        chip('job', job ? (callsign ? `${job} · ${callsign}` : job) : '');
    },

    tags({ head, gang }) {
        if (head !== undefined) chip('headtag', clean(head));
        if (gang !== undefined) chip('gangtag', clean(gang));
    },

    status(s) {
        stat('stat-health', s.health);
        stat('stat-armour', s.armour);
        stat('stat-stamina', s.stamina);
        stat('stat-oxygen', s.oxygen);
        $('stat-armour').classList.toggle('hidden', !s.armour);

        $('voice').classList.toggle('talking', !!s.talking);
        $('voice').classList.toggle('hidden', !s.voice && !s.talking);
        setText('voiceMode', s.voice || 'Talking');

        setText('street', s.cross ? `${s.street} / ${s.cross}` : (s.street || ''));
        setText('zone', s.zone || '');
        setText('heading', s.heading || 'N');
        setText('time', s.time || '');
        if (s.players !== undefined && s.players !== null) setText('players', s.players);
    },

    vehicle(v) {
        const el = $('speedo');
        if (!v || !settings.showSpeedo) return el.classList.add('hidden');
        el.classList.remove('hidden');
        setText('speed', v.speed);
        setText('unit', v.unit === 'kmh' ? 'KM/H' : 'MPH');
        setText('gear', v.gear === 0 ? 'R' : (v.speed === 0 && v.rpm < 0.25 ? 'N' : v.gear));

        const rpm = Math.max(0, Math.min(1, v.rpm));
        const arc = $('rpmArc');
        arc.style.strokeDashoffset = ARC - ARC * rpm;
        arc.classList.toggle('redline', rpm > 0.9);

        $('fuel').style.width = v.fuel + '%';
        $('fuel').classList.toggle('low', v.fuel <= 15);
        $('engine').style.width = v.engine + '%';
        $('engine').classList.toggle('low', v.engine <= 30);

        const lights = $('lights');
        lights.classList.toggle('on', v.lights === 'on');
        lights.classList.toggle('high', v.lights === 'high');
        $('locked').classList.toggle('on', !!v.locked);
    },
};

window.addEventListener('message', (e) => {
    const { action, data } = e.data || {};
    if (handlers[action]) handlers[action](data);
});
