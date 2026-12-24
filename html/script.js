const box = document.getElementById('box');
const dots = document.getElementById('dots');
const blocks = document.getElementById('blocks');
const percent = document.getElementById('percent');
const pct = document.getElementById('pct');
let frame = null, hide = null, ring = 0, segments = 0, was = [-1, -1, -1];

function build(rings, parts) {
    if (rings !== ring) {
        dots.innerHTML = '';
        for (let i = 0; i < rings; i++) {
            const dot = document.createElement('i');
            dot.style.transform = 'rotate(' + (360 / rings) * i + 'deg) translateY(-5.9vh)';
            dots.appendChild(dot);
        }
        ring = rings;
    }
    if (parts !== segments) {
        blocks.innerHTML = '';
        for (let i = 0; i < parts; i++) blocks.appendChild(document.createElement('i'));
        segments = parts;
    }
}

function paint(value) {
    const shown = Math.round(value * 100);
    const lit = Math.round(value * ring);
    const filled = Math.round(value * segments);
    if (shown !== was[0]) {
        percent.textContent = shown;
        pct.textContent = shown + '%';
    }
    if (lit !== was[1]) Array.prototype.forEach.call(dots.children, (el, i) => el.classList.toggle('on', i < lit));
    if (filled !== was[2]) Array.prototype.forEach.call(blocks.children, (el, i) => el.classList.toggle('on', i < filled));
    was = [shown, lit, filled];
}

function close(delay) {
    clearTimeout(hide);
    hide = setTimeout(() => {
        box.classList.remove('in');
        hide = setTimeout(() => box.classList.remove('show', 'cancel'), 280);
    }, delay);
}

window.addEventListener('message', (event) => {
    const data = event.data;
    if (data.action === 'start') {
        cancelAnimationFrame(frame);
        clearTimeout(hide);
        const root = document.documentElement.style;
        root.setProperty('--accent', data.accent);
        root.setProperty('--cancelled', data.cancelled);
        root.setProperty('--text', data.text);
        root.setProperty('--empty', data.empty);
        root.setProperty('--bottom', data.bottom + 'vh');
        document.body.style.zoom = data.scale || 1;
        build(data.ring || 36, data.segments || 14);
        document.getElementById('label').textContent = data.label || '';
        document.getElementById('description').textContent = data.description || '';
        box.classList.remove('cancel', 'bar', 'wheel');
        box.classList.add(data.style === 'wheel' ? 'wheel' : 'bar', 'show');
        was = [-1, -1, -1];
        paint(0);
        requestAnimationFrame(() => box.classList.add('in'));
        const began = performance.now();
        const run = (now) => {
            const value = Math.min(1, (now - began) / data.duration);
            paint(value);
            if (value < 1) frame = requestAnimationFrame(run);
        };
        frame = requestAnimationFrame(run);
    } else if (data.action === 'done') {
        cancelAnimationFrame(frame);
        paint(1);
        close(250);
    } else if (data.action === 'cancel') {
        cancelAnimationFrame(frame);
        document.getElementById('label').textContent = data.message || '';
        box.classList.add('cancel');
        close(700);
    }
});
