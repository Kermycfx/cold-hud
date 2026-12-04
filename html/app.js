(() => {
    const PREFIX = window.COLD_HUD_PREFIX || '';
    const RES = typeof GetParentResourceName === 'function' ? GetParentResourceName() : 'cold-hud';
    const nui = (name, body = {}) => fetch(`https://${RES}/${PREFIX}${name}`, {
        method: 'POST', headers: { 'Content-Type': 'application/json' }, body: JSON.stringify(body),
    }).then(r => r.json()).catch(() => null);
    const esc = (s) => String(s ?? '').replace(/[&<>"']/g, c => ({ '&': '&amp;', '<': '&lt;', '>': '&gt;', '"': '&quot;', "'": '&#39;' }[c]));
    const clean = (s) => (s || '').replace(/~[a-zA-Z]~/g, '').replace(/\^\d/g, '').trim();

    const ICON = {
        mic: '<svg viewBox="0 0 24 24"><path d="M12 15a3 3 0 003-3V6a3 3 0 00-6 0v6a3 3 0 003 3zm5-3a5 5 0 01-10 0H5a7 7 0 006 6.9V21h2v-2.1A7 7 0 0019 12h-2z"/></svg>',
        heart: '<svg viewBox="0 0 24 24"><path d="M12 21s-7.5-4.6-9.5-9.2C1.2 8.6 3.3 5 6.7 5c2 0 3.5 1.1 5.3 3 1.8-1.9 3.3-3 5.3-3 3.4 0 5.5 3.6 4.2 6.8C19.5 16.4 12 21 12 21z"/></svg>',
        shield: '<svg viewBox="0 0 24 24"><path d="M12 2l8 3v6c0 5-3.4 9.4-8 11-4.6-1.6-8-6-8-11V5l8-3zm0 2.2L6 6.4V11c0 3.9 2.5 7.4 6 8.8V4.2z"/></svg>',
        fuel: '<svg viewBox="0 0 24 24"><path d="M4 3h9v18H4V3zm2 2v5h5V5H6zm9 3l3 3v7a1 1 0 002 0v-8l-3-3 1-1 3 3v9a3 3 0 01-6 0v-5h-1V8z"/></svg>',
        globe: '<svg viewBox="0 0 24 24"><path d="M12 2a10 10 0 100 20 10 10 0 000-20zm6.9 6h-3a15 15 0 00-1.3-3.9A8 8 0 0118.9 8zM12 4c.8 1.2 1.5 2.5 1.9 4h-3.8c.4-1.5 1.1-2.8 1.9-4zM4.3 14a8 8 0 010-4h3.4a16 16 0 000 4H4.3zm.8 2h3a15 15 0 001.3 3.9A8 8 0 015.1 16zm3-8h-3a8 8 0 014.3-3.9C8.9 5.3 8.4 6.6 8.1 8zM12 20c-.8-1.2-1.5-2.5-1.9-4h3.8c-.4 1.5-1.1 2.8-1.9 4zm2.3-6H9.7a14 14 0 010-4h4.6a14 14 0 010 4zm.3 5.9c.6-1.2 1-2.5 1.3-3.9h3a8 8 0 01-4.3 3.9zm1.7-5.9a16 16 0 000-4h3.4a8 8 0 010 4h-3.4z"/></svg>',
        dove: '<svg viewBox="0 0 24 24"><path d="M21 3l-8 5-4-1-6 6 5 1-2 6 6-5 1 4 4-7 4-9z"/></svg>',
        diamond: '<svg viewBox="0 0 24 24"><path d="M12 2l10 10-10 10L2 12z"/></svg>',
        badge: '<svg viewBox="0 0 24 24"><path d="M4 6h16v13H4zM9 3h6v3H9zm-2 8h4v2H7zm0 3h7v2H7zm9-3a2 2 0 110 4 2 2 0 010-4z"/></svg>',
        user: '<svg viewBox="0 0 24 24"><path d="M12 12a5 5 0 100-10 5 5 0 000 10zm0 2c-5 0-9 2.5-9 5.5V22h18v-2.5C21 16.5 17 14 12 14z"/></svg>',
        id: '<svg viewBox="0 0 24 24"><path d="M3 5h18v14H3zm2 2v10h14V7zm2 2h4v4H7zm6 0h4v1.5h-4zm0 3h4v1.5h-4z"/></svg>',
        discord: '<svg viewBox="0 0 24 24"><path d="M19.3 5.3A17 17 0 0015 4l-.5 1a15 15 0 00-5 0L9 4a17 17 0 00-4.3 1.3C2 9.4 1.3 13.4 1.6 17.3A17 17 0 006.9 20l1.1-1.8a11 11 0 01-1.7-.8l.4-.3a12 12 0 0010.6 0l.4.3-1.7.8L17.1 20a17 17 0 005.3-2.7c.4-4.5-.7-8.5-3.1-12zM8.5 15c-1 0-1.9-1-1.9-2.1S7.4 10.8 8.5 10.8s1.9 1 1.9 2.1S9.5 15 8.5 15zm7 0c-1 0-1.9-1-1.9-2.1s.8-2.1 1.9-2.1 1.9 1 1.9 2.1-.8 2.1-1.9 2.1z"/></svg>',
        engine: '<svg viewBox="0 0 24 24"><path d="M7 5h6v2h-2v2h4l2 2h2v-2h2v8h-2v-2h-2l-2 2H9l-2-2H5v3H3V9h2v3h2V9h2V7H7V5z"/></svg>',
    };

    const root = document.getElementById('cold-hud') || Object.assign(document.createElement('div'), { id: 'cold-hud' });
    if (!root.parentNode) (document.body ? document.body.appendChild(root) : document.addEventListener('DOMContentLoaded', () => document.body.appendChild(root)));
    root.classList.add('ch-off');
    root.innerHTML = `
    <div class="ch-area ch-hidden" data-el="area"></div>
    <div class="ch-vote ch-panel ch-hidden" data-el="vote"></div>
    <div class="ch-results ch-panel ch-hidden" data-el="results"></div>
    <div class="ch-mapheader ch-box" data-el="mapheader">
        <img data-el="logo" alt=""><span>ID: <b class="ch-acc" data-el="pid">0</b></span>
        <span class="ch-discord" data-el="discord"></span><span class="ch-acc" data-el="time">00:00</span>
    </div>
    <div class="ch-statusbar" data-el="statusbar">
        <div class="ch-box ch-mic" data-el="mic">${ICON.mic}</div>
        <div class="ch-box ch-bar ch-health" data-el="health"><i></i>${ICON.heart}</div>
        <div class="ch-box ch-bar ch-armour" data-el="armour"><i></i>${ICON.shield}</div>
    </div>
    <div class="ch-topbar" data-el="topbar">
        <div class="ch-strip-wrap"><div class="ch-strip" data-el="strip"></div><i class="ch-needle"></i></div>
        <div class="ch-top-street" data-el="street"></div>
        <div class="ch-top-zone"><span data-el="zone"></span><b class="ch-acc" data-el="postal"></b></div>
    </div>
    <div class="ch-details" data-el="details"></div>
    <div class="ch-speedo ch-hidden" data-el="speedo">
        <div class="ch-speed"><b data-el="speed">0</b><span data-el="unit">MPH</span></div>
        <div class="ch-gear" data-el="gear">N</div>
        <div class="ch-vrow">${ICON.fuel}<div class="ch-mini"><i data-el="fuel"></i></div></div>
        <div class="ch-vrow">${ICON.engine}<div class="ch-mini"><i data-el="engine"></i></div></div>
        <div class="ch-vflags"><span data-el="lights">LIGHTS</span><span data-el="locked">LOCKED</span></div>
    </div>
    <div class="ch-modal ch-hidden" data-el="modal"></div>`;

    const els = {};
    root.querySelectorAll('[data-el]').forEach(el => { els[el.dataset.el] = el; });
    const hide = (k, h) => els[k] && els[k].classList.toggle('ch-hidden', !!h);
    const text = (k, v) => { const el = els[k]; if (el && el.textContent !== String(v ?? '')) el.textContent = v ?? ''; };

    let settings = {};
    let colours = [];
    let profile = {};
    let job = null;
    let tags = {};
    let world = null;
    let inVehicle = false;
    let votesHidden = false;
    let modal = null;

    function applyAnchor(a) {
        if (!a) return;
        const s = root.style;
        s.setProperty('--map-l', (a.left * 100) + 'vw');
        s.setProperty('--map-b', ((1 - a.bottom) * 100) + 'vh');
        s.setProperty('--map-w', (a.width * 100) + 'vw');
        s.setProperty('--map-h', (a.height * 100) + 'vh');
    }

    function item(icon, label, value) {
        return `<span class="ch-item"><i class="ch-ico">${ICON[icon] || ''}</i><span class="ch-chip"><b>${esc(label)}:</b> <span class="ch-acc">${esc(value || 'N/A')}</span></span></span>`;
    }

    function renderDetails() {
        const rows = [];
        if (world) {
            rows.push([item('globe', 'Area of Play', world.aop || 'State Wide')]);
            const pr = settings.priorityDetails !== false ? (world.priorities || []) : [];
            const mine = pr.find(p => p.name === world.region) || pr[0];
            rows.push([item('dove', 'Peacetime', world.peacetime || 'Disabled'), item('diamond', 'Priority Status', mine ? mine.text : 'N/A')]);
            if (settings.priorityDetails !== false && pr.length > 1) {
                const others = pr.map(p => item('diamond', p.name, p.text));
                for (let i = 0; i < others.length; i += 2) rows.push(others.slice(i, i + 2));
            }
        }
        rows.push([item('badge', 'Callsign', job && job.callsign), item('id', 'Dept', job && job.job)]);
        if (settings.playerDetails !== false) {
            rows.push([item('user', 'Gangtag', clean(tags.gang || ''))]);
            rows.push([item('user', 'Headtag', clean(tags.head || ''))]);
            rows.push([item('id', 'ID', profile.id), item('discord', 'Name', clean(profile.discordName || profile.name || ''))]);
        }
        els.details.innerHTML = rows.map(r => `<div class="ch-row">${r.join('')}</div>`).join('');
        root.classList.toggle('ch-top-right', settings.detailsLocation === 'top-right');
    }

    const POINTS = ['N', 'NE', 'E', 'SE', 'S', 'SW', 'W', 'NW'];
    (function buildStrip() {
        let html = '';
        for (let rep = -1; rep <= 1; rep++) {
            for (let d = 0; d < 360; d += 15) {
                const deg = d + rep * 360;
                const label = d % 45 === 0 ? POINTS[d / 45] : '';
                html += `<span class="ch-tick ${label ? 'ch-major' : ''}" style="left:${(deg + 360) * 3}px">${label ? `<em>${label}</em>` : ''}</span>`;
            }
        }
        els.strip.innerHTML = html;
    })();

    let areaTimer = null;
    function showArea(a) {
        const mode = settings.areaNotifications || 'all';
        if (mode === 'hidden') return;
        if (mode === 'priorities' && !a.status) return;
        els.area.innerHTML = `<div>Welcome to <b>${esc(a.region)}</b></div>` +
            (a.status ? `<div class="ch-area-row"><b>${esc(a.status)}</b><span>${esc(a.time || '')}</span></div>` : '');
        hide('area', false);
        els.area.classList.remove('ch-fade');
        clearTimeout(areaTimer);
        areaTimer = setTimeout(() => { els.area.classList.add('ch-fade'); setTimeout(() => hide('area', true), 400); }, 6000);
    }

    function renderVote() {
        const v = world && world.vote;
        if (!v || votesHidden) { hide('results', true); return; }
        const total = v.options.reduce((n, o) => n + o.votes, 0) || 0;
        els.results.innerHTML = `<h3>Live Voting Results [${Math.max(0, v.left)}s]</h3>` + v.options.map((o, i) => {
            const pct = total ? Math.round(o.votes / total * 100) : 0;
            return `<div class="ch-opt ${v.mine === i + 1 ? 'ch-sel' : ''}"><span class="ch-num">${i + 1}</span><span>${esc(o.label)}</span><span class="ch-right">${pct}% [${o.votes}]</span><em style="width:${pct}%"></em></div>`;
        }).join('') + `<small>/vote to vote, /togglevotes to toggle visibility</small>`;
        hide('results', false);
    }

    function seg(name, value, options) {
        return `<div class="ch-seg" data-setting="${name}">${options.map(([v, l]) => `<button class="${String(settings[name]) === String(v) ? 'ch-on' : ''}" data-val="${v}">${esc(l)}</button>`).join('')}</div>`;
    }
    function card(title, desc, body) {
        return `<div class="ch-card"><h4>${esc(title)}</h4><p>${esc(desc)}</p>${body}</div>`;
    }

    const modals = {
        settings() {
            return `<div class="ch-panel ch-settings"><div class="ch-title">User Interface Settings</div><div class="ch-cards">
                ${card('Player Details Visibility', "If you don't want to see your username and headtags, this hides the player details section.", seg('playerDetails', settings.playerDetails, [[true, 'Show Player Details'], [false, 'Hide Player Details']]))}
                ${card('Details Location', 'Move the details section from the bottom left to the top right.', seg('detailsLocation', settings.detailsLocation, [['bottom-left', 'Bottom Left'], ['top-right', 'Top Right']]))}
                ${card('Map Visibility', 'For a more realistic experience, only show the minimap in a vehicle.', seg('mapVisibility', settings.mapVisibility, [['always', 'Always Show'], ['vehicle', 'Only Show In Vehicle']]))}
                ${card('Priority Zones Visibility', "Hidden zones still send area notifications, they just won't be pinned to your interface.", seg('priorityDetails', settings.priorityDetails, [[true, 'Show Details'], [false, 'Hide Details']]))}
                ${card('Server Details Visibility', 'The server details shown above the minimap.', seg('serverDetails', settings.serverDetails, [[true, 'Show Details'], [false, 'Hide Details']]))}
                ${card('Area Notifications', "'Priorities' only shows when a priority is active in that area, 'All' always shows.", seg('areaNotifications', settings.areaNotifications, [['hidden', 'Hidden'], ['priorities', 'Priorities'], ['all', 'All']]))}
                ${card('Speed Unit', 'Used by the speedometer.', seg('speedUnit', settings.speedUnit, [['mph', 'MPH'], ['kmh', 'KM/H']]))}
                ${card('Top Compass', 'Compass, street and postal at the top of the screen.', seg('showCompass', settings.showCompass, [[true, 'Show'], [false, 'Hide']]))}
                ${card('Speedometer', 'Show the speedometer in vehicles.', seg('showSpeedo', settings.showSpeedo, [[true, 'Show'], [false, 'Hide']]))}
                <div></div></div>
                ${colours.length ? `<div class="ch-card ch-wide"><h4>Accent Colours</h4><p>Pick a colour for the interface.</p><div class="ch-swatches">${colours.map(c => `<button class="ch-swatch ${c === settings.accent ? 'ch-on' : ''}" style="background:${esc(c)}" data-accent="${esc(c)}"></button>`).join('')}</div></div>` : ''}
                <div class="ch-foot"><button data-close>Close</button></div></div>`;
        },
        admin() {
            const w = world || {};
            const pt = (w.regionList || []).map(r => {
                const p = (w.peacetimeList || {})[r];
                return `<div class="ch-line" data-pt="${esc(r)}"><b>${esc(r)}</b><button>${p ? esc(p) : 'Disabled'}</button></div>`;
            }).join('');
            const pr = (w.priorities || []).map(p => `<div class="ch-line" data-prio="${esc(p.name)}"><b>${esc(p.name)}</b><button>${esc(p.text)}</button></div>`).join('');
            return `<div class="ch-panel ch-admin"><div class="ch-title">Interface Management</div><div class="ch-cards">
                <div class="ch-card"><h4>Peacetime</h4><p>This controls the peacetime status across the server.</p>${pt}</div>
                <div class="ch-card"><h4>Priority Zones</h4><p>This controls the active priority zones across the server.</p>${pr}</div>
                <div class="ch-card"><h4>Area of Play</h4><p>This controls the active area of play across the server.</p>
                    <div class="ch-line"><b>${esc(w.aop || 'State Wide')}</b><button disabled>Active for ${esc(w.aopFor || '0 Minutes')}</button></div>
                    <form class="ch-form" data-form="aop"><input name="aop" placeholder="New area of play" maxlength="40" required><button>Set</button></form></div>
                <div class="ch-card"><h4>Area of Play Vote</h4><p>Let players vote on the next area of play.</p>
                    ${w.vote ? `<div class="ch-line"><b>Vote running</b><button data-endvote>End now</button></div>` : `<form class="ch-form ch-col" data-form="vote"><input name="options" placeholder="Blaine County, Mirror Park, South Los Santos" required><input name="seconds" type="number" min="15" max="600" value="120" required><button>Start Vote</button></form>`}</div>
                </div><div class="ch-foot"><button data-close>Close</button></div></div>
                <div class="ch-panel ch-side ch-hidden" data-el="side"></div>`;
        },
        vote() {
            const v = world && world.vote;
            if (!v) return `<div class="ch-panel ch-votepanel"><h3>Area of Play Vote</h3><p class="ch-muted">There's no vote right now.</p><div class="ch-foot"><button data-close>Close</button></div></div>`;
            return `<div class="ch-panel ch-votepanel"><h3>Area of Play Vote</h3><p class="ch-muted">Select an option from those below to cast your vote!</p>
                ${v.options.map((o, i) => `<div class="ch-opt"><span class="ch-num">${i + 1}</span><span>${esc(o.label)}</span><button class="ch-right ${v.mine === i + 1 ? 'ch-on' : ''}" data-cast="${i + 1}">${v.mine === i + 1 ? 'Voted' : 'Vote'}</button></div>`).join('')}
                <div class="ch-foot"><button data-close>Close</button></div></div>`;
        },
    };

    function openModal(name) {
        modal = name;
        els.modal.innerHTML = modals[name]();
        hide('modal', false);
    }
    function closeModal() {
        modal = null;
        hide('modal', true);
        els.modal.innerHTML = '';
        nui('close');
    }

    function sidePanel(html) {
        const side = els.modal.querySelector('[data-el="side"]');
        if (!side) return;
        side.innerHTML = html;
        side.classList.remove('ch-hidden');
    }

    els.modal.addEventListener('click', (e) => {
        const t = e.target.closest('button');
        if (!t) return;
        if (t.dataset.close !== undefined) return closeModal();
        const segEl = t.closest('[data-setting]');
        if (segEl && t.dataset.val !== undefined) {
            let v = t.dataset.val;
            if (v === 'true') v = true; else if (v === 'false') v = false;
            settings[segEl.dataset.setting] = v;
            nui('saveSettings', settings);
            return openModal('settings');
        }
        if (t.dataset.accent) { settings.accent = t.dataset.accent; root.style.setProperty('--accent', settings.accent); nui('saveSettings', settings); return openModal('settings'); }
        if (t.dataset.cast) { nui('castVote', { option: Number(t.dataset.cast) }); return; }
        if (t.dataset.endvote !== undefined) { nui('admin', { type: 'endVote' }); return; }
        if (t.dataset.sideclose !== undefined) return els.modal.querySelector('[data-el="side"]').classList.add('ch-hidden');
        const pt = t.closest('[data-pt]');
        if (pt) {
            const r = pt.dataset.pt;
            return sidePanel(`<h3>Peacetime: ${esc(r)}</h3><p class="ch-muted">Leave minutes empty for no time limit.</p>
                <form class="ch-form ch-col" data-form="peacetime" data-region="${esc(r)}"><label>Minutes</label><input name="minutes" type="number" min="0" max="600" placeholder="Minutes">
                <div class="ch-foot"><button type="button" data-sideclose>Close</button><button type="button" data-ptoff="${esc(r)}">Disable</button><button>Enable</button></div></form>`);
        }
        if (t.dataset.ptoff) { nui('admin', { type: 'peacetime', region: t.dataset.ptoff, enabled: false }); return; }
        const pr = t.closest('[data-prio]');
        if (pr) {
            const n = pr.dataset.prio;
            return sidePanel(`<h3>Manage ${esc(n)}</h3><p class="ch-muted">Manage the priority zone using the controls below.</p>
                <form class="ch-form ch-col" data-form="priority" data-zone="${esc(n)}"><label>Priority Type</label>
                <select name="status"><option value="available">Available</option><option value="active">In Progress</option><option value="cooldown">Cooldown</option><option value="hold">On Hold</option></select>
                <label>Minutes</label><input name="minutes" type="number" min="0" max="600" placeholder="Minutes">
                <div class="ch-foot"><button type="button" data-sideclose>Close</button><button>Create Priority</button></div></form>`);
        }
    });

    els.modal.addEventListener('submit', (e) => {
        e.preventDefault();
        const f = e.target;
        const d = Object.fromEntries(new FormData(f).entries());
        if (f.dataset.form === 'aop') nui('admin', { type: 'aop', aop: d.aop });
        if (f.dataset.form === 'vote') nui('admin', { type: 'vote', options: d.options.split(',').map(s => s.trim()).filter(Boolean).slice(0, 6), seconds: Number(d.seconds) });
        if (f.dataset.form === 'peacetime') nui('admin', { type: 'peacetime', region: f.dataset.region, enabled: true, minutes: Number(d.minutes) || 0 });
        if (f.dataset.form === 'priority') nui('admin', { type: 'priority', zone: f.dataset.zone, status: d.status, minutes: Number(d.minutes) || 0 });
        const side = els.modal.querySelector('[data-el="side"]');
        if (side && f.closest('[data-el="side"]')) side.classList.add('ch-hidden');
    });

    window.addEventListener('keydown', (e) => { if (e.key === 'Escape' && modal) closeModal(); });

    const handlers = {
        visible(show) { root.classList.toggle('ch-off', !show); },
        anchor: applyAnchor,
        settings(s) {
            settings = s.settings || s;
            if (s.colours) colours = s.colours;
            root.style.setProperty('--accent', settings.accent || '#4a90e2');
            hide('mapheader', settings.serverDetails === false);
            renderDetails();
            if (modal === 'settings') openModal('settings');
        },
        profile(p) {
            profile = p;
            text('pid', p.id);
            if (p.logo) els.logo.src = p.logo;
            hide('logo', !p.logo);
            els.discord.innerHTML = p.discord ? esc(p.discord).replace(/\/([^/]+)$/, '/<b class="ch-acc">$1</b>') : esc(p.serverName || '');
            renderDetails();
        },
        job(j) { job = j; renderDetails(); },
        tags(t) {
            if (t.head !== undefined) tags.head = t.head;
            if (t.gang !== undefined) tags.gang = t.gang;
            renderDetails();
        },
        world(w) {
            world = w;
            renderDetails();
            renderVote();
            if (modal === 'admin') {
                const side = els.modal.querySelector('[data-el="side"]');
                const sideOpen = side && !side.classList.contains('ch-hidden') ? side.innerHTML : null;
                const focused = document.activeElement && els.modal.contains(document.activeElement);
                if (!focused && !sideOpen) openModal('admin');
            }
            if (modal === 'vote') openModal('vote');
        },
        area: showArea,
        votesHidden(h) { votesHidden = h; renderVote(); },
        open(name) { openModal(name); },
        status(s) {
            const h = els.health.querySelector('i'), a = els.armour.querySelector('i');
            h.style.width = s.health + '%';
            a.style.width = s.armour + '%';
            els.health.classList.toggle('ch-low', s.health <= 25);
            els.mic.classList.toggle('ch-talking', !!s.talking);
            els.mic.dataset.mode = s.voice || '';
            text('street', s.cross ? `${s.street} / ${s.cross}` : s.street);
            text('zone', s.zone);
            text('postal', s.postal ? ` · ${s.postal}` : '');
            if (typeof s.deg === 'number') els.strip.style.transform = `translateX(${-(s.deg + 360) * 3}px)`;
            hide('topbar', settings.showCompass === false);
            text('time', s.time);
            root.classList.toggle('ch-map-hidden', !!s.mapHidden);
        },
        vehicle(v) {
            inVehicle = !!v;
            if (!v || settings.showSpeedo === false) return hide('speedo', true);
            hide('speedo', false);
            text('speed', v.speed);
            text('unit', v.unit === 'kmh' ? 'KM/H' : 'MPH');
            text('gear', v.gear === 0 ? 'R' : (v.speed === 0 && v.rpm < 0.25 ? 'N' : v.gear));
            els.fuel.style.width = v.fuel + '%';
            els.fuel.classList.toggle('ch-low', v.fuel <= 15);
            els.engine.style.width = v.engine + '%';
            els.engine.classList.toggle('ch-low', v.engine <= 30);
            els.lights.classList.toggle('ch-on', v.lights !== 'off');
            els.locked.classList.toggle('ch-on', !!v.locked);
        },
    };

    window.addEventListener('message', (e) => {
        const data = e.data || {};
        if (typeof data.action !== 'string' || !data.action.startsWith(PREFIX)) return;
        const fn = handlers[data.action.slice(PREFIX.length)];
        if (fn) fn(data.data);
    });
})();
