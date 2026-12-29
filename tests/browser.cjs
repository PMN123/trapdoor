// Run only against a fresh local checkout started with TRAPDOOR_DRAFT_MODE=cached.
// The original walkthrough writes to its own local graph. The overtime lab is stateless.
const { chromium } = require('playwright');
const assert = require('node:assert/strict');
const fs = require('node:fs');
const path = require('node:path');

const base = 'http://127.0.0.1:' + (process.env.TRAPDOOR_PORT || '8713') + '/';
const capture = process.argv.includes('--capture');
const output = '.jac/verification';
const widths = [[1920,1080],[1440,900],[1280,720],[1024,768],[768,1024],[390,844],[320,640]];

(async () => {
  const browser = await chromium.launch({headless:true});
  const page = await browser.newPage({viewport:{width:1440,height:900}, acceptDownloads:true});
  const errors = [];
  const calls = [];
  page.setDefaultTimeout(9000);
  page.on('console', msg => { if (msg.type() === 'error') errors.push(msg.text()); });
  page.on('pageerror', err => errors.push(err.message));
  page.on('response', res => {
    if (res.status() >= 400) errors.push(res.status() + ' ' + res.url());
    if (res.url().includes('/function/')) calls.push(res.url().split('/').pop());
  });
  const loc = q => page.locator(q);
  const button = name => page.getByRole('button',{name});
  const screenshot = async name => {
    if (capture) await page.screenshot({path:path.join(output,name+'.png'),fullPage:true});
  };
  const compare = async (ref, candidate) => {
    await loc('.comparison').waitFor();
    assert.deepEqual(await loc('.comparison strong').allTextContents(),
      [String(ref),String(candidate),(candidate > ref ? '+' : '')+String(candidate-ref)]);
  };
  const action = async fn => {
    // Jac memoizes identical read-only calls. Observe the rendered result.
    await fn();
    await loc('.comparison').waitFor();
  };
  const select = value => action(()=>page.getByLabel('Candidate calculation').selectOption(value));
  const fixture = id => action(()=>button(new RegExp('^'+id)).click());
  const layout = async (width,height) => {
    await page.setViewportSize({width,height});
    const issues = await page.evaluate(() => {
      const elements = document.querySelectorAll('.lab button, .lab a, .lab select, .lab input, .lab .witness, .lab .comparison');
      return [...elements].filter(el => {
        const box = el.getBoundingClientRect();
        return box.width && (box.left < -1 || box.right > innerWidth+1 || el.scrollWidth > el.clientWidth+2 && el.clientWidth > 0 && el.tagName !== 'INPUT');
      }).map(el=>el.outerHTML.slice(0,100));
    });
    assert.deepEqual(issues,[], 'overflow at '+width+': '+issues.join(' '));
    assert.ok(await page.evaluate(()=>document.documentElement.scrollWidth <= innerWidth));
  };
  try {
    if (capture) fs.mkdirSync(output,{recursive:true});
    await page.goto(base);
    await loc('.lab-link').waitFor();
    await loc('.lab-link').click();
    await compare(32,64);
    assert.equal(await loc('tbody tr').count(),10);
    assert.ok(calls.includes('overtime_lab'));
    assert.equal(await loc('tbody .bad').count(),3);
    assert.match(await loc('.reduction').innerText(), /112 h → 81 h/);
    for (const [w,h] of widths) {
      await layout(w,h);
      if ([1440,390].includes(w)) await screenshot('lab-'+w);
    }
    await page.getByText('Sources and assumptions').click();
    assert.deepEqual(await loc('.lab-sources a').evaluateAll(links => links.map(a => new URL(a.href).hostname)),
      ['uscode.house.gov','www.ecfr.gov','www.ecfr.gov','www.dol.gov']);
    await page.getByText('Sources and assumptions').click();
    await page.setViewportSize({width:1440,height:900});
    const download = page.waitForEvent('download');
    await loc('a[download]').click();
    const file = await download;
    const receipt = JSON.parse(fs.readFileSync(await file.path(),'utf8'));
    assert.equal(receipt.schema,'trapdoor.overtime.v1');
    assert.equal(receipt.comparison.result.actual,64);
    assert.equal(receipt.comparison.suite.length,10);
    assert.equal(receipt.input.candidate,'stack');
    assert.deepEqual(receipt.input.days,receipt.comparison.result.days);
    if (capture) await file.saveAs(path.join(output,'example.json'));
    await page.getByLabel('Conflicts only').check();
    assert.equal(await loc('tbody tr').count(),3);
    await action(()=>button('Replay counterexample').click());
    await compare(16,17);
    assert.equal(await loc('#schedule').innerText(),'Reduced schedule');
    await action(()=>button('Test correction').click());
    await compare(16,16);
    assert.equal(await loc('tbody .good').count(),10);
    assert.match(await loc('.repair-delta').innerText(), /H01, H04, H05/);
    assert.match(await loc('.repair-delta').innerText(), /New conflicts 0/);
    await action(()=>button('Restore candidate').click());
    await compare(16,17);
    await action(()=>button('Test correction').click());
    await compare(16,16);
    await layout(320,640);
    await page.setViewportSize({width:1440,height:900});
    await page.getByLabel('Conflicts only').check();
    await page.getByText('No conflicts in this suite.').waitFor();
    await page.getByLabel('Conflicts only').uncheck();
    await fixture('H02');
    await select('period');
    await compare(1,0);
    await select('weekly');
    await compare(1,0);
    await fixture('H06');
    await compare(0,10);
    await fixture('W01');
    await select('average');
    await compare(10,0);
    await screenshot('weekly');
    await action(()=>page.getByLabel('Agreed system').selectOption('hospital'));
    await compare(0,0);
    await select('stack');
    await fixture('H01');
    await compare(32,64);
    const day = page.getByLabel('Day 1 hours',{exact:true});
    for (const input of ['', '8.5', '8h', '-1', '25']) {
      await day.fill(input);
      assert.equal(await loc('.comparison, a[download], .reduction').count(),0);
      const before = calls.length;
      await button('Run tests').click();
      assert.match(await loc('[role=alert]').innerText(),/Day 1/);
      assert.equal(calls.length,before);
    }
    await day.fill('8');
    await action(()=>day.press('Enter'));
    await compare(24,48);
    // Simulate an unavailable service once. Never replace a successful response.
    await day.fill('9');
    await page.route('**/function/overtime_lab', route => route.fulfill({
      status:200,contentType:'application/json',body:JSON.stringify({ok:false,error:'offline'})
    }),{times:1});
    await button('Run tests').click();
    await loc('[role=alert]').waitFor();
    assert.equal(await loc('.comparison').count(),0);
    await action(()=>button('Run tests').click());
    await compare(25,50);
    console.log('Lab OK: 7 widths, fixture filter, four mutations, correction, reduction, invalid drafts, retry, links and export.');
    assert.deepEqual(errors,[]);
    if (!process.argv.includes('--walkthrough')) return;
    await page.getByRole('link',{name:'Policy walkthrough'}).click();
    const advance = loc('.advance-button');
    await advance.waitFor();
    assert.equal(await advance.innerText(),'Run baseline');
    for (let i=1; i<=8; i++) {
      await advance.click();
      await page.waitForFunction(n => document.querySelectorAll('.stage-step.complete').length === n ||
        !!document.querySelector('.stage-error'), i);
      assert.equal(await loc('.stage-error').count(),0,await loc('.stage-error').allInnerTexts());
      if (i===5) assert.match(await loc('body').innerText(),/C-003/);
      if (i===7) assert.match(await loc('.proposal-sha').innerText(),/^[0-9a-f]{64}$/);
    }
    await loc('.answer-card.revealed .answer-claim').waitFor();
    assert.match(await loc('body').innerText(),/FALLBACK_CACHED|CACHED/i);
    await page.keyboard.press('r');
    assert.equal(await advance.innerText(),'Run baseline');
    assert.equal(await loc('.answer-card.revealed').count(),0);
    assert.deepEqual(errors,[]);
    console.log('Original walkthrough OK: all 9 stages, broad control, seal, cached reveal and keyboard reset. No console or page errors.');
  } catch (e) {
    console.error(errors, (await loc('body').innerText()).slice(0,850));
    throw e;
  } finally {
    await browser.close();
  }
})().catch(e => { console.error(e); process.exitCode=1; });
