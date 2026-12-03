import { mkdtempSync, readFileSync, writeFileSync, mkdirSync, openSync, closeSync } from 'node:fs';
import { tmpdir } from 'node:os';
import { resolve, join, dirname } from 'node:path';
import { fileURLToPath, pathToFileURL } from 'node:url';
import { spawn } from 'node:child_process';
import { injectExpression, inspectExpression, STYLE_REVISION } from '../src/codex-skin.mjs';

const root = resolve(dirname(fileURLToPath(import.meta.url)), '..');
const browser = process.argv[2];
if (!browser) throw new Error('Usage: node tools/verify-skin-browser.mjs <Chromium executable> [evidence directory]');
const evidence = resolve(process.argv[3] || mkdtempSync(join(tmpdir(), 'skin-browser-')));
mkdirSync(evidence, { recursive: true });
const state = { themeId: 'verification-only', image: { mime: 'image/png', data: readFileSync(join(root, 'assets/default-launcher-background-960x720.png')).toString('base64') } };
const html = `<!doctype html><html><head><meta charset="utf-8"><style>
*{box-sizing:border-box}body{margin:0;font:18px system-ui}#root{background:white;min-height:100vh;padding:32px}
[data-app-shell-workspace]{position:relative;min-height:600px}[data-app-shell-surface-backing]{position:absolute;inset:0;background:white}
main{position:relative;padding:32px;border-radius:20px}h1{margin-top:0}.user-message{padding:20px;border-radius:16px;max-width:550px}p{line-height:1.8}
</style></head><body><div id="root"><div data-app-shell-workspace><div data-app-shell-surface-backing="true" aria-hidden="true"></div><main><h1>大硕主题中心 · 背景兼容验证</h1><p>新版桌面的背景底板透明，主题图片应能显示。</p><p class="user-message">用户消息保持深底白字，文字清晰可读。</p><p>这是一张隔离测试页面，不读取实际聊天内容。</p><pre id="result">checking</pre></main></div></div>
<img id="verification-image" hidden src="data:image/png;base64,${state.image.data}"><script>
${injectExpression(state)};
window.addEventListener('load',()=>{const image=document.getElementById('verification-image');
const inspected=${inspectExpression};const result={imageDecoded:image.naturalWidth>0,wallpaper:getComputedStyle(document.documentElement).backgroundImage.includes('data:image/png'),root:getComputedStyle(document.getElementById('root')).backgroundColor,backing:getComputedStyle(document.querySelector('[data-app-shell-surface-backing]')).backgroundColor,userText:getComputedStyle(document.querySelector('.user-message')).color,userBackground:getComputedStyle(document.querySelector('.user-message')).backgroundColor,revision:inspected.styleRevision};
const passed=result.imageDecoded&&result.wallpaper&&result.root==='rgba(0, 0, 0, 0)'&&result.backing==='rgba(0, 0, 0, 0)'&&result.userText==='rgb(255, 255, 255)'&&result.revision===${JSON.stringify(STYLE_REVISION)};
document.getElementById('result').textContent=JSON.stringify(result,null,2);document.body.dataset.testResult=passed?'pass':'fail';});
</script></body></html>`;
const fixture = join(evidence, 'fixture.html'); writeFileSync(fixture, html);
const out = openSync(join(evidence, 'rendered.html'), 'w');
const err = openSync(join(evidence, 'browser.log'), 'w');
const child = spawn(browser, ['--headless=new', '--disable-gpu', '--no-first-run', '--no-default-browser-check', '--allow-file-access-from-files', `--user-data-dir=${join(evidence, 'browser-profile')}`, '--window-size=1000,740', '--virtual-time-budget=2500', `--screenshot=${join(evidence, 'background-compatibility.png')}`, '--dump-dom', pathToFileURL(fixture).href], { windowsHide: true, stdio: ['ignore', out, err] });
await new Promise((res, rej) => { const timer=setTimeout(()=>{child.kill();rej(new Error('Browser verification timed out'));},30000);child.once('error',e=>{clearTimeout(timer);rej(e)});child.once('exit',code=>{clearTimeout(timer);code===0?res():rej(new Error(`Browser exit ${code}`))}); });
closeSync(out);closeSync(err);
const rendered = readFileSync(join(evidence, 'rendered.html'), 'utf8');
if (!rendered.includes('data-test-result="pass"')) throw new Error('Rendered background verification failed');
console.log('PASS: rendered background, decoded image, transparent shell, user message contrast, style revision.');
console.log(join(evidence, 'background-compatibility.png'));
