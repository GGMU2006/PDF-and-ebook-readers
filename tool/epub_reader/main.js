import './vendor/view.js'
import { ZipReader, BlobReader, TextWriter, configure } from './vendor/vendor/zip.js'

configure({ useWebWorkers: false })

const resourceTypes = {
    jpg: 'image/jpeg',
    jpeg: 'image/jpeg',
    png: 'image/png',
    gif: 'image/gif',
    webp: 'image/webp',
    svg: 'image/svg+xml',
    bmp: 'image/bmp',
    avif: 'image/avif',
    css: 'text/css',
    ttf: 'font/ttf',
    otf: 'font/otf',
    woff: 'font/woff',
    woff2: 'font/woff2',
    mp3: 'audio/mpeg',
    m4a: 'audio/mp4',
    mp4: 'video/mp4',
}

const extensionOf = name => {
    const last = name.split('/').pop() ?? ''
    const dot = last.lastIndexOf('.')
    return dot < 0 ? '' : last.slice(dot + 1).toLowerCase()
}

const dirnameOf = name => {
    const index = name.lastIndexOf('/')
    return index < 0 ? '' : name.slice(0, index)
}

// Some third-party EPUBs have a broken/regenerated OPF that omits image (and
// other) manifest entries while chapter HTML still references them. foliate-js
// only rewrites hrefs listed in the manifest, so those images stay as relative
// file:// paths and fail to load. Add missing resources after opening the book
// but before its first section is loaded.
const addMissingManifestItems = async (file, book) => {
    const reader = new ZipReader(new BlobReader(file))
    try {
        const entries = await reader.getEntries()
        const byName = new Map(entries.map(entry => [entry.filename, entry]))
        const containerEntry = byName.get('META-INF/container.xml')
        if (!containerEntry) return
        const containerXml = await containerEntry.getData(new TextWriter())
        const container = new DOMParser().parseFromString(containerXml, 'application/xml')
        const rootfile = [...container.getElementsByTagNameNS('*', 'rootfile')]
            .map(element => element.getAttribute('full-path'))
            .find(Boolean)
        if (!rootfile) return
        const opfDir = dirnameOf(rootfile)
        const manifest = book.resources?.manifest
        if (!manifest) return
        const existing = new Set(manifest.map(item => item.href))
        let counter = 0
        for (const entry of entries) {
            if (entry.directory) continue
            const type = resourceTypes[extensionOf(entry.filename)]
            if (!type) continue
            let relative = entry.filename
            if (opfDir) {
                if (!relative.startsWith(`${opfDir}/`)) continue
                relative = relative.slice(opfDir.length + 1)
            }
            const href = opfDir ? `${opfDir}/${relative}` : relative
            if (existing.has(href)) continue
            const id = `auto-resource-${counter++}`
            const item = {
                id,
                href,
                mediaType: type,
                properties: undefined,
                mediaOverlay: undefined,
            }
            manifest.push(item)
            book.resources.manifestById?.set(id, item)
            existing.add(href)
        }
    } finally {
        await reader.close()
    }
}

// Huawei WebView 114 predates Object.groupBy (Chromium 117). foliate-js uses
// it when parsing OPF metadata, so provide the standard null-prototype grouping
// behavior before opening any book.
if (typeof Object.groupBy !== 'function') {
    Object.defineProperty(Object, 'groupBy', {
        configurable: true,
        writable: true,
        value: function groupBy(items, callback) {
            const result = Object.create(null)
            let index = 0
            for (const item of items) {
                const key = String(callback(item, index++))
                if (result[key]) result[key].push(item)
                else result[key] = [item]
            }
            return result
        },
    })
}

if (typeof Map.groupBy !== 'function') {
    Object.defineProperty(Map, 'groupBy', {
        configurable: true,
        writable: true,
        value: function groupBy(items, callback) {
            const result = new Map()
            let index = 0
            for (const item of items) {
                const key = callback(item, index++)
                const group = result.get(key)
                if (group) group.push(item)
                else result.set(key, [item])
            }
            return result
        },
    })
}

const view = document.getElementById('view')
const bridge = globalThis.FlutterBridge

let state = { fontScale: 1, theme: 'light', cfi: '' }
let chunks = []
let expectedBytes = 0
let receivedBytes = 0
let opened = false

const post = value => {
    try {
        bridge?.postMessage(JSON.stringify(value))
    } catch (error) {
        // The host bridge may disappear during teardown.
    }
}

const themePalette = {
    light: { bg: '#ffffff', fg: '#202124', link: '#174ea6' },
    sepia: { bg: '#f4ecd8', fg: '#4b3a2a', link: '#6b4e2e' },
    dark: { bg: '#121212', fg: '#dedad5', link: '#8ab4f8' },
}

const palette = () => themePalette[state.theme] ?? themePalette.light

const bookCss = () => {
    const { bg, fg, link } = palette()
    const fontPercent = Math.round(state.fontScale * 100)
    return `
        @namespace epub "http://www.idpf.org/2007/ops";
        html {
            font-size: ${fontPercent}% !important;
            background-color: ${bg} !important;
            color-scheme: ${state.theme === 'dark' ? 'dark' : 'light'};
        }
        body {
            background-color: ${bg} !important;
            color: ${fg} !important;
        }
        a:link, a:visited { color: ${link} !important; }
        p, li, blockquote, dd {
            line-height: 1.55;
            text-align: justify;
            -webkit-hyphens: auto;
            hyphens: auto;
            orphans: 2;
            widows: 2;
        }
        pre { white-space: pre-wrap !important; }
        img, svg { max-width: 100% !important; height: auto !important; }
        aside[epub|type~="endnote"],
        aside[epub|type~="footnote"],
        aside[epub|type~="note"],
        aside[epub|type~="rearnote"] { display: none; }
    `
}

const applyOuterTheme = () => {
    const { bg } = palette()
    document.documentElement.style.backgroundColor = bg
    document.body.style.backgroundColor = bg
    if (view.style) view.style.backgroundColor = bg
}

const textOf = value => {
    if (!value) return ''
    if (typeof value === 'string') return value
    if (typeof value.value === 'string') return value.value
    const first = Object.values(value).find(v => typeof v === 'string')
    return first ?? ''
}

const tocLabel = item => textOf(item?.label ?? item)

const flattenToc = (items, depth = 0, output = []) => {
    for (const item of items ?? []) {
        output.push({
            label: tocLabel(item),
            href: item?.href ?? '',
            depth,
        })
        if (item?.subitems) flattenToc(item.subitems, depth + 1, output)
    }
    return output
}

const reportError = error => {
    post({ type: 'error', message: String(error?.message ?? error) })
}

view.addEventListener('relocate', event => {
    const detail = event.detail ?? {}
    const cfi = detail.cfi ?? ''
    if (cfi) state.cfi = cfi
    post({
        type: 'relocate',
        cfi,
        fraction: Number.isFinite(detail.fraction) ? detail.fraction : 0,
        tocLabel: tocLabel(detail.tocItem),
    })
})

const openBook = async file => {
    try {
        await view.open(file)
        opened = true
        try {
            await addMissingManifestItems(file, view.book)
        } catch (error) {
            console.warn('Could not repair EPUB manifest', error)
        }
        view.renderer?.setStyles?.(bookCss())
        applyOuterTheme()

        const metadata = view.book?.metadata ?? {}
        post({
            type: 'metadata',
            title: textOf(metadata.title),
            author: textOf(metadata.author),
        })
        post({ type: 'toc', items: flattenToc(view.book?.toc) })

        let restored = false
        if (state.cfi) {
            try {
                await view.init({ lastLocation: state.cfi })
                restored = true
            } catch (error) {
                // A CFI from another layout/font is not fatal; fall back to start.
            }
        }
        if (!restored) await view.init({ showTextStart: true })
        post({ type: 'ready', restored })
    } catch (error) {
        reportError(error)
    }
}

const applySettings = () => {
    if (!opened) return
    view.renderer?.setStyles?.(bookCss())
    applyOuterTheme()
}

window.epubApp = {
    configure(config) {
        state = {
            fontScale: Number(config?.fontScale) || 1,
            theme: config?.theme || 'light',
            cfi: config?.cfi || '',
        }
    },
    begin(total) {
        chunks = []
        expectedBytes = Number(total) || 0
        receivedBytes = 0
    },
    append(base64) {
        const binary = atob(base64)
        const bytes = new Uint8Array(binary.length)
        for (let index = 0; index < binary.length; index++) {
            bytes[index] = binary.charCodeAt(index)
        }
        chunks.push(bytes)
        receivedBytes += bytes.length
    },
    async finish() {
        if (expectedBytes > 0 && receivedBytes !== expectedBytes) {
            reportError(`EPUB bytes incomplete: ${receivedBytes}/${expectedBytes}`)
            return
        }
        const bytes = new Uint8Array(receivedBytes)
        let offset = 0
        for (const chunk of chunks) {
            bytes.set(chunk, offset)
            offset += chunk.length
        }
        chunks = []
        const file = new File([bytes], 'book.epub', { type: 'application/epub+zip' })
        await openBook(file)
    },
    async next() {
        try { await view.next() } catch (error) { reportError(error) }
    },
    async prev() {
        try { await view.prev() } catch (error) { reportError(error) }
    },
    async goTo(href) {
        try { await view.goTo(href) } catch (error) { reportError(error) }
    },
    setFontScale(value) {
        const numeric = Number(value)
        if (!Number.isFinite(numeric)) return
        state.fontScale = Math.min(1.6, Math.max(0.8, numeric))
        applySettings()
    },
    setTheme(value) {
        if (!themePalette[value]) return
        state.theme = value
        applySettings()
    },
}

window.addEventListener('error', event => {
    reportError(event.error ?? event.message ?? 'script error')
})
window.addEventListener('unhandledrejection', event => {
    reportError(event.reason ?? 'unhandled rejection')
})

post({ type: 'readyForBook' })
