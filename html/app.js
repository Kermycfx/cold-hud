(() => {
    const PREFIX = window.COLD_HUD_PREFIX || '';
    const ARC = 440;

    const TEMPLATE = `
    <section data-el="server" class="ch-server ch-card">
        <div class="ch-server-top">
            <img data-el="logo" class="ch-logo" alt="">
            <div class="ch-server-text">
                <div data-el="serverName" class="ch-server-name"></div>
                <div class="ch-sub"><span data-el="time">00:00</span> · <span data-el="players">0</span> online</div>
            </div>
            <div class="ch-pid">ID <b data-el="playerId">0</b></div>
        </div>
        <div class="ch-profile">
            <img data-el="avatar" class="ch-avatar ch-hidden" alt="">
            <div style="min-width:0">
                <div data-el="discordName" class="ch-name"></div>
                <div class="ch-chips">
                    <span data-el="staff" class="ch-chip ch-accent ch-hidden"></span>
                    <span data-el="job" class="ch-chip ch-hidden"></span>
                    <span data-el="headtag" class="ch-chip ch-hidden"></span>
                    <span data-el="gangtag" class="ch-chip ch-hidden"></span>
                </div>
            </div>
        </div>
    </section>
    <section data-el="location" class="ch-location">
        <div data-el="heading" class="ch-compass">N</div>
        <div><div data-el="street" class="ch-street"></div><div data-el="zone" class="ch-sub"></div></div>
    </section>
    <section data-el="status" class="ch-status">
        <div data-el="health" class="ch-stat" style="--c:#ff4d6d"><svg viewBox="0 0 24 24"><path d="M12 21s-7.5-4.6-9.5-9.2C1.2 8.6 3.3 5 6.7 5c2 0 3.5 1.1 5.3 3 1.8-1.9 3.3-3 5.3-3 3.4 0 5.5 3.6 4.2 6.8C19.5 16.4 12 21 12 21z"/></svg><i></i></div>
        <div data-el="armour" class="ch-stat" style="--c:#4dabff"><svg viewBox="0 0 24 24"><path d="M12 2l8 3v6c0 5-3.4 9.4-8 11-4.6-1.6-8-6-8-11V5l8-3z"/></svg><i></i></div>
        <div data-el="stamina" class="ch-stat" style="--c:#ffd166"><svg viewBox="0 0 24 24"><path d="M13 2L4 14h6l-1 8 9-12h-6l1-8z"/></svg><i></i></div>
        <div data-el="oxygen" class="ch-stat ch-hidden" style="--c:#7ae7ff"><svg viewBox="0 0 24 24"><circle cx="8" cy="14" r="4"/><circle cx="16" cy="8" r="3"/><circle cx="17" cy="17" r="2"/></svg><i></i></div>
        <div data-el="voice" class="ch-voice"><svg viewBox="0 0 24 24"><path d="M12 15a3 3 0 003-3V6a3 3 0 00-6 0v6a3 3 0 003 3zm5-3a5 5 0 01-10 0H5a7 7 0 006 6.9V21h2v-2.1A7 7 0 0019 12h-2z"/></svg><span data-el="voiceMode">Normal</span></div>
    </section>
    <section data-el="speedo" class="ch-speedo ch-hidden">
        <svg class="ch-gauge" viewBox="0 0 200 200">
            <path class="ch-track" d="M 30 150 A 80 80 0 1 1 170 150"/>
            <path data-el="rpmArc" class="ch-rpm" d="M 30 150 A 80 80 0 1 1 170 150"/>
        </svg>
        <div class="ch-speed"><div data-el="speed" class="ch-speed-num">0</div><div data-el="unit" class="ch-unit">MPH</div></div>
        <div data-el="gear" class="ch-gear">N</div>
        <div class="ch-vbars">
            <div class="ch-vbar"><span>FUEL</span><div><i data-el="fuel"></i></div></div>
            <div class="ch-vbar"><span>ENG</span><div><i data-el="engine"></i></div></div>
        </div>
        <div class="ch-icons"><span data-el="lights" class="ch-ico">LIGHTS</span><span data-el="locked" class="ch-ico">LOCKED</span></div>
    </section>`;

    let root = document.getElementById('cold-hud');
    if (!root) {
        root = document.createElement('div');
        root.id = 'cold-hud';
        document.body.appendChild(root);
    }
    root.classList.add('ch-off');
    root.innerHTML = TEMPLATE;

    const els = {};
    root.querySelectorAll('[data-el]').forEach((el) => { els[el.dataset.el] = el; });
    let settings = {};

    const setText = (key, value) => {
        const el = els[key];
        if (el && el.textContent !== String(value)) el.textContent = value;
    };
    const hide = (key, hidden) => els[key] && els[key].classList.toggle('ch-hidden', !!hidden);
    const chip = (key, text) => { setText(key, text || ''); hide(key, !text); };
    const stat = (key, value) => {
        const el = els[key];
        if (value === undefined || value === null) return el.classList.add('ch-hidden');
        el.classList.remove('ch-hidden');
        el.style.setProperty('--v', value + '%');
        el.classList.toggle('ch-low', value <= 20);
    };
    const clean = (s) => (s || '').replace(/~[a-zA-Z]~/g, '').trim();

    const handlers = {
        visible(show) { root.classList.toggle('ch-off', !show); },

        settings(s) {
            settings = s;
            root.style.setProperty('--accent', s.accent || '#5ac8fa');
            hide('server', !s.showServerCard);
            hide('status', !s.showStatus);
            hide('location', !s.showLocation);
            if (!s.showSpeedo) hide('speedo', true);
        },

        profile(p) {
            setText('serverName', p.serverName || '');
            setText('playerId', p.id);
            if (p.logo) els.logo.src = p.logo;
            hide('logo', !p.logo);
            setText('discordName', p.discordName || p.name || '');
            hide('avatar', !p.avatar);
            if (p.avatar) els.avatar.src = p.avatar;
            chip('staff', p.staff);
        },

        job({ job, callsign }) { chip('job', job ? (callsign ? `${job} · ${callsign}` : job) : ''); },

        tags({ head, gang }) {
            if (head !== undefined) chip('headtag', clean(head));
            if (gang !== undefined) chip('gangtag', clean(gang));
        },

        status(s) {
            stat('health', s.health);
            stat('armour', s.armour);
            stat('stamina', s.stamina);
            stat('oxygen', s.oxygen);
            hide('armour', !s.armour);
            els.voice.classList.toggle('ch-talking', !!s.talking);
            hide('voice', !s.voice && !s.talking);
            setText('voiceMode', s.voice || 'Talking');
            setText('street', s.cross ? `${s.street} / ${s.cross}` : (s.street || ''));
            setText('zone', s.zone || '');
            setText('heading', s.heading || 'N');
            setText('time', s.time || '');
            if (s.players !== undefined && s.players !== null) setText('players', s.players);
        },

        vehicle(v) {
            if (!v || !settings.showSpeedo) return hide('speedo', true);
            hide('speedo', false);
            setText('speed', v.speed);
            setText('unit', v.unit === 'kmh' ? 'KM/H' : 'MPH');
            setText('gear', v.gear === 0 ? 'R' : (v.speed === 0 && v.rpm < 0.25 ? 'N' : v.gear));
            const rpm = Math.max(0, Math.min(1, v.rpm));
            els.rpmArc.style.strokeDashoffset = ARC - ARC * rpm;
            els.rpmArc.classList.toggle('ch-redline', rpm > 0.9);
            els.fuel.style.width = v.fuel + '%';
            els.fuel.classList.toggle('ch-low', v.fuel <= 15);
            els.engine.style.width = v.engine + '%';
            els.engine.classList.toggle('ch-low', v.engine <= 30);
            els.lights.classList.toggle('ch-on', v.lights === 'on');
            els.lights.classList.toggle('ch-high', v.lights === 'high');
            els.locked.classList.toggle('ch-on', !!v.locked);
        },
    };

    window.addEventListener('message', (e) => {
        const data = e.data || {};
        if (typeof data.action !== 'string' || !data.action.startsWith(PREFIX)) return;
        const handler = handlers[data.action.slice(PREFIX.length)];
        if (handler) handler(data.data);
    });
})();
