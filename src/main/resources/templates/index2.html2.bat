<!doctype html>
<html lang="zh-CN">
<head>
    <meta charset="utf-8" />
    <meta name="viewport" content="width=device-width, initial-scale=1" />
    <title>xctai · Chat</title>
    <style>
        :root {
            --bg: #0b0f14;
            --panel: #0f141a;
            --panel-2: #121821;
            --text: #e6edf3;
            --muted: #9aa4af;
            --primary: #3b82f6;
            --primary-2: #60a5fa;
            --danger: #ef4444;
            --radius: 16px;
            --shadow: 0 10px 30px rgba(0,0,0,.35);
        }
        * { box-sizing: border-box; }
        html, body { height: 100%; }
        body { margin:0; background: var(--bg); color: var(--text); font: 15px/1.5 system-ui, -apple-system, Segoe UI, Roboto, Helvetica, Arial, "Apple Color Emoji", "Segoe UI Emoji"; }

        /* Layout */
        .app { display: grid; grid-template-rows: auto 1fr auto; height: 100dvh; max-width: 980px; margin: 0 auto; }
        header { display:flex; align-items:center; gap:12px; padding:16px; position: sticky; top:0; background:linear-gradient(180deg, rgba(11,15,20,.9), rgba(11,15,20,.6) 60%, transparent); backdrop-filter: blur(8px); z-index: 2; }
        .logo { display:flex; align-items:center; gap:10px; }
        .logo-badge { width:34px; height:34px; border-radius: 10px; display:grid; place-items:center; background:linear-gradient(145deg, var(--primary), var(--primary-2)); box-shadow: var(--shadow); }
        .logo-badge svg { filter: drop-shadow(0 4px 10px rgba(59,130,246,.35)); }
        .logo h1 { font-size:16px; margin:0; letter-spacing:.3px; font-weight:600; }
        .spacer { flex:1; }
        .icon-btn { background: transparent; border: 1px solid #1f2a36; color: var(--muted); padding:8px 10px; border-radius: 10px; cursor:pointer; display:inline-flex; align-items:center; gap:8px; transition: .2s ease; }
        .icon-btn:hover { color: var(--text); border-color:#2a394a; background:#0e1520; }

        /* Messages */
        .chat { padding: 14px; overflow:auto; }
        .empty { max-width: 640px; margin: 8vh auto; text-align: center; color: var(--muted); opacity:.9; }
        .empty h2 { color: var(--text); font-size: 22px; margin: 10px 0 6px; }
        .empty p { margin: 0; }

        .msg-list { max-width: 860px; margin: 0 auto; display:flex; flex-direction: column; gap: 14px; }
        .msg { display:flex; gap:12px; align-items:flex-start; }
        .msg .avatar { width:32px; height:32px; border-radius: 8px; display:grid; place-items:center; flex: 0 0 auto; }
        .msg.user .avatar { background:#1b2736; }
        .msg.ai .avatar { background: linear-gradient(145deg, #1a2533, #16202b); }
        .msg .bubble { background: var(--panel); border:1px solid #1c2733; padding: 12px 14px; border-radius: 12px; box-shadow: 0 8px 24px rgba(0,0,0,.2); max-width: 100%; }
        .msg.user .bubble { background: #0f1621; }
        .bubble p { margin:0; white-space: pre-wrap; word-wrap: break-word; }

        /* Composer */
        .composer-wrap { position: sticky; bottom:0; background: linear-gradient(0deg, rgba(11,15,20,1), rgba(11,15,20,.7) 60%, transparent); backdrop-filter: blur(8px); padding: 16px; }
        .composer { max-width: 860px; margin: 0 auto; display:flex; gap: 10px; align-items: flex-end; }
        .textarea { flex:1; background: var(--panel-2); border:1px solid #1f2a36; border-radius: var(--radius); padding: 12px 14px; color: var(--text); resize: none; min-height: 52px; max-height: 40dvh; outline: none; box-shadow: inset 0 1px 0 rgba(255,255,255,.02); }
        .textarea:focus { border-color:#2a394a; }
        .send { background: var(--primary); border:none; color:#fff; padding: 12px 16px; border-radius: 14px; font-weight:600; cursor:pointer; transition:.2s ease; box-shadow: 0 10px 24px rgba(59,130,246,.35); }
        .send[disabled] { opacity:.5; cursor:not-allowed; box-shadow:none; }
        .send:hover { transform: translateY(-1px); }

        .row { display:flex; align-items:center; gap: 10px; color: var(--muted); font-size: 13px; margin-top: 8px; }
        .row code { background:#0c121a; padding: 2px 6px; border-radius: 6px; border:1px solid #16202b; color: #cbd5e1; }
        .danger { color: var(--danger); }

        /* Loading dots */
        .dots { display:inline-grid; grid-auto-flow: column; gap:4px; }
        .dot { width:6px; height:6px; border-radius:50%; background:#7aa2d6; opacity:.35; animation: bounce 1.2s infinite; }
        .dot:nth-child(2){ animation-delay:.2s }
        .dot:nth-child(3){ animation-delay:.4s }
        @keyframes bounce { 0%,80%,100%{ transform: translateY(0); opacity:.35 } 40%{ transform: translateY(-6px); opacity:1 } }

        /* Modal */
        dialog { border:none; border-radius: 14px; padding:0; width:min(520px, 92vw); background: var(--panel-2); color: var(--text); box-shadow: var(--shadow); }
        .modal { padding: 18px; }
        .modal h3 { margin: 0 0 12px; font-size: 18px; }
        .field { display:grid; gap:6px; margin: 10px 0 14px; }
        .input { width: 100%; background:#0f1621; border:1px solid #1f2a36; border-radius: 10px; padding: 10px 12px; color: var(--text); }
        .modal .actions { display:flex; justify-content: flex-end; gap:8px; margin-top: 8px; }
        .btn { background:#1b2736; border:1px solid #243244; color:#d1d8e0; padding:8px 12px; border-radius:10px; cursor:pointer; }
        .btn.primary { background: var(--primary); border-color: transparent; color:#fff; }

        @media (max-width:600px){
            header { padding:12px; }
            .composer-wrap { padding: 12px; }
        }
    </style>
</head>
<body>
<div class="app">
    <header>
        <div class="logo">
            <div class="logo-badge" aria-hidden="true">
                <svg width="20" height="20" viewBox="0 0 24 24" fill="none" xmlns="http://www.w3.org/2000/svg">
                    <path d="M12 2l2.39 4.84L20 7.27l-3.9 3.8L17.3 18l-5.3-2.78L6.7 18l1.2-6.93L4 7.27l5.61-.43L12 2z" fill="white" opacity=".95"/>
                </svg>
            </div>
            <h1>xctai · Chat</h1>
        </div>
        <span class="spacer"></span>
        <button id="settingsBtn" class="icon-btn" title="设置 / Settings">
            <svg width="18" height="18" viewBox="0 0 24 24" fill="none" xmlns="http://www.w3.org/2000/svg" aria-hidden="true">
                <path d="M12 15.5a3.5 3.5 0 1 0 0-7 3.5 3.5 0 0 0 0 7Z" stroke="currentColor" stroke-width="1.6"/>
                <path d="M19.4 15a7.96 7.96 0 0 0 .1-1 7.96 7.96 0 0 0-.1-1l2.1-1.6a.5.5 0 0 0 .1-.7l-2-3.4a.5.5 0 0 0-.6-.2l-2.4 1a8 8 0 0 0-1.7-1l-.3-2.6a.5.5 0 0 0-.5-.4h-4a.5.5 0 0 0-.5.4l-.3 2.6a8 8 0 0 0-1.7 1l-2.4-1a.5.5 0 0 0-.6.2l-2 3.4a.5.5 0 0 0 .1.7L4.6 13a7.96 7.96 0 0 0-.1 1 7.96 7.96 0 0 0 .1 1l-2.1 1.6a.5.5 0 0 0-.1.7l2 3.4a.5.5 0 0 0 .6.2l2.4-1c.5.4 1.1.7 1.7 1l.3 2.6a.5.5 0 0 0 .5.4h4a.5.5 0 0 0 .5-.4l.3-2.6c.6-.3 1.2-.6 1.7-1l2.4 1a.5.5 0 0 0 .6-.2l2-3.4a.5.5 0 0 0-.1-.7L19.4 15Z" stroke="currentColor" stroke-width="1.6"/>
            </svg>
            设置
        </button>
    </header>

    <main id="chat" class="chat" aria-live="polite" aria-busy="false">
        <div id="empty" class="empty">
            <h2>こんにちは、xctai へようこそ 👋</h2>
            <p>像 GPT 网页一样对话。在下方输入你的问题，或按 <code>Ctrl/⌘ + Enter</code> 发送。</p>
        </div>
        <div id="list" class="msg-list" hidden></div>
    </main>

    <div class="composer-wrap">
        <div class="composer">
            <textarea id="input" class="textarea" rows="1" placeholder="输入你的问题…"></textarea>
            <button id="send" class="send" aria-label="发送 (Ctrl/⌘ + Enter)">发送</button>
        </div>
        <div class="row">
            <span>接口：<code id="endpointCode">http://localhost:8080/ai/chat</code></span>
            <span>·</span>
            <span>发送采用 GET：<code>?prompt=...</code></span>
            <span class="spacer"></span>
            <span>按 <code>Ctrl/⌘ + Enter</code> 快速发送</span>
        </div>
    </div>
</div>

<dialog id="settings">
    <form method="dialog" class="modal" id="settingsForm">
        <h3>设置</h3>
        <div class="field">
            <label for="endpoint">后端接口 Base URL</label>
            <input id="endpoint" class="input" type="text" value="http://localhost:8080/ai/chat" />
            <small style="color:var(--muted)">将以 <code>?prompt=...</code> 方式发起 GET 请求</small>
        </div>
        <div class="actions">
            <button class="btn" value="cancel">取消</button>
            <button class="btn primary" id="saveSettings" value="default">保存</button>
        </div>
    </form>
</dialog>

<script>
    const els = {
        chat: document.getElementById('chat'),
        list: document.getElementById('list'),
        empty: document.getElementById('empty'),
        input: document.getElementById('input'),
        send: document.getElementById('send'),
        endpointCode: document.getElementById('endpointCode'),
        settingsBtn: document.getElementById('settingsBtn'),
        settingsDlg: document.getElementById('settings'),
        endpointInput: document.getElementById('endpoint'),
        saveSettings: document.getElementById('saveSettings'),
    };
    // 读取/保存接口地址和聊天记录到 localStorage
    const state = {
        endpoint: localStorage.getItem('xctai:endpoint') || 'http://localhost:8080/ai/chat',
        messages: JSON.parse(localStorage.getItem('xctai:messages') || '[]'),
        loading: false,
        ctrlDown: false,
        aborter: null,
    };

    // init
    els.endpointCode.textContent = state.endpoint;
    els.endpointInput.value = state.endpoint;

    function persist(){
        localStorage.setItem('xctai:messages', JSON.stringify(state.messages));
        localStorage.setItem('xctai:endpoint', state.endpoint);
    }

    function scrollToBottom(){
        requestAnimationFrame(() => {
            els.chat.scrollTop = els.chat.scrollHeight;
        });
    }

    function showListIfNeeded(){
        if(state.messages.length){ els.empty.hidden = true; els.list.hidden = false; }
    }

    function renderMessage(role, content, pending=false){
        const item = document.createElement('div');
        item.className = `msg ${role}`;
        const avatar = document.createElement('div');
        avatar.className = 'avatar';
        avatar.innerHTML = role === 'user' ?
            '<svg width="16" height="16" viewBox="0 0 24 24" fill="currentColor" xmlns="http://www.w3.org/2000/svg"><path d="M12 12a5 5 0 1 0-5-5 5 5 0 0 0 5 5Zm0 2c-5 0-9 2.5-9 5.5V22h18v-2.5C21 16.5 17 14 12 14Z"/></svg>' :
            '<svg width="16" height="16" viewBox="0 0 24 24" fill="currentColor" xmlns="http://www.w3.org/2000/svg"><path d="M12 2a7 7 0 0 0-7 7v4a7 7 0 0 0 14 0V9a7 7 0 0 0-7-7Z" opacity=".9"/></svg>';

        const bubble = document.createElement('div');
        bubble.className = 'bubble';
        const p = document.createElement('p');
        p.textContent = content;
        bubble.appendChild(p);

        item.appendChild(avatar);
        item.appendChild(bubble);

        els.list.appendChild(item);
        showListIfNeeded();
        scrollToBottom();

        if(pending){
            const dots = document.createElement('span');
            dots.className = 'dots';
            dots.innerHTML = '<span class="dot"></span><span class="dot"></span><span class="dot"></span>';
            p.appendChild(document.createTextNode(' '));
            p.appendChild(dots);
        }

        return { item, bubble, p };
    }

    function setLoading(on){
        state.loading = on;
        els.chat.setAttribute('aria-busy', String(on));
        els.send.disabled = on;
    }

    async function send(){
        const text = els.input.value.trim();
        if(!text || state.loading) return;

        // render user
        state.messages.push({ role: 'user', content: text });
        renderMessage('user', text);
        persist();

        els.input.value = '';
        els.input.style.height = 'auto';

        // render pending ai
        const pending = renderMessage('ai', '正在思考…', true);

        // call backend
        const url = state.endpoint + '?prompt=' + encodeURIComponent(text);
        setLoading(true);
        state.aborter = new AbortController();

        try {
            const res = await fetch(url, { method: 'GET', signal: state.aborter.signal });
            if(!res.ok){
                throw new Error('HTTP ' + res.status + ' ' + res.statusText);
            }
            const data = await res.text();
            pending.p.textContent = data || '(空响应)';
            state.messages.push({ role: 'ai', content: data });
        } catch (err){
            console.error(err);
            pending.p.innerHTML = `<span class="danger">请求失败：</span> ${String(err.message || err)}`;
            state.messages.push({ role: 'ai', content: '错误：' + String(err.message || err) });
        } finally {
            setLoading(false);
            state.aborter = null;
            persist();
            scrollToBottom();
        }
    }

    // restore history
    if(state.messages.length){
        for(const m of state.messages){ renderMessage(m.role, m.content); }
        showListIfNeeded();
    }

    // auto-resize textarea
    els.input.addEventListener('input', () => {
        els.input.style.height = 'auto';
        els.input.style.height = Math.min(els.input.scrollHeight, window.innerHeight * 0.4) + 'px';
    });

    // send events
    els.send.addEventListener('click', send);
    // 快捷键（Ctrl/⌘+Enter 发送）
    els.input.addEventListener('keydown', (e) => {
        if((e.key === 'Enter' && (e.ctrlKey || e.metaKey))){ e.preventDefault(); send(); }
    });

    // settings
    els.settingsBtn.addEventListener('click', () => {
        els.endpointInput.value = state.endpoint;
        els.settingsDlg.showModal();
    });
    els.saveSettings.addEventListener('click', () => {
        const v = els.endpointInput.value.trim();
        if(v){ state.endpoint = v; els.endpointCode.textContent = v; persist(); }
    });

    // Abort on Escape when loading（Esc 在加载中断请求）
    window.addEventListener('keydown', (e) => {
        if(e.key === 'Escape' && state.loading && state.aborter){ state.aborter.abort(); }
    });

    // Expose for quick debug
    window.xctai = { state };
</script>
</body>
</html>
