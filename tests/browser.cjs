const { chromium } = require('playwright')
const { pathToFileURL } = require('node:url')
const path = require('node:path')
const assert = require('node:assert/strict')

async function test() {
  const browser = await chromium.launch({executablePath: process.env.CHROMIUM || undefined})
  try {
    const page = await browser.newPage({offline: true, viewport: {width: 720, height: 900}})
    const errors = []
    page.on('pageerror', e => errors.push(e.message))
    page.on('request', request => {
      if (/^https?:/.test(request.url())) errors.push(request.url())
    })
    await page.goto(pathToFileURL(path.resolve(__dirname, '../web/index.html')).href)
    const close = page.locator('#close')
    await close.waitFor()
    const measure = el => [el.offsetLeft, el.offsetTop, el.offsetWidth, el.offsetHeight]
    assert.deepEqual(await close.evaluate(measure), [16, 16, 44, 44])
    await page.waitForFunction(() => {
      const sheet = document.querySelector('#panel').getBoundingClientRect()
      const chat = document.querySelector('#chat').getBoundingClientRect()
      return Math.abs((sheet.top - chat.top) * 402 / chat.width - 407) < 0.1
    })
    const {x, y, width, height} = await close.boundingBox()
    await page.mouse.move(x + width / 2, y + height / 2)
    await page.mouse.down()
    await page.waitForFunction(() => {
      const m = getComputedStyle(document.querySelector('#close')).transform
      return m !== 'none' && new DOMMatrixReadOnly(m).m11 > 1.4
    })
    await page.mouse.move(x + width * 2.5, y + height * 0.6, {steps: 10})
    const [sx, sy, dx] = await close.evaluate(el => {
      const m = new DOMMatrixReadOnly(getComputedStyle(el).transform)
      return [m.m11, m.m22, m.m41]
    })
    assert(sx > sy && dx > 0)
    await page.mouse.up()
    await page.waitForFunction(() => !document.querySelector('#close').style.transform)
    assert.equal(await page.locator('#panel').evaluate(el => el.inert), false)
    await page.emulateMedia({reducedMotion: 'reduce'})
    await close.click()
    await page.click('#open:enabled')
    await page.click('#add')
    const note = '👩🏿‍🦱'.repeat(120)
    await page.fill('#reason', note + 'end')
    assert.equal(await page.inputValue('#reason'), note)
    await page.fill('#reason', 'I want to join the next photo walk.')
    await page.click('#send')
    await page.waitForSelector('#quote')
    assert.equal(await page.textContent('#message'), 'I want to join the next photo walk.')
    await page.click('#accept')
    await page.waitForSelector('#accepted')
    await page.click('#again')
    await page.click('#send')
    await page.waitForSelector('#card')
    assert.equal(await page.isVisible('#quote'), false)
    await page.click('#dismiss')
    await page.waitForSelector('#result')
    assert.deepEqual(errors, [])
    console.log('Offline controls, drag cancellation, limit and both review paths passed.')
  } finally {
    await browser.close()
  }
}

test().catch(error => { console.error(error); process.exitCode = 1 })
