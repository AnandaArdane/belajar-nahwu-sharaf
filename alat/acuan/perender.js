// Menggambar berkas .dc.html di browser. Dimuat sebagai ./support.js oleh berkas desain.
// Hanya mendukung bagian format yang dipakai desain ini. Tag sc-*, dc-*, atau x-* lain dianggap galat,
// supaya acuan tidak diam-diam salah.
(() => {
  class DCLogic {
    constructor(props) {
      this.props = props;
      this.state = {};
    }
    setState(ubah) {
      Object.assign(this.state, typeof ubah === 'function' ? ubah(this.state, this.props) : ubah);
      this.gambarUlang?.();
    }
    renderVals() {
      return {};
    }
  }

  const LUBANG = /\{\{\s*([^}]+?)\s*\}\}/g;

  function nilai(jalur, data) {
    if (jalur === 'true') return true;
    if (jalur === 'false') return false;
    return jalur.split('.').reduce((o, k) => o?.[k], data);
  }

  const isi = (teks, data) => teks.replace(LUBANG, (_, jalur) => nilai(jalur, data) ?? '');

  // Atribut yang isinya satu lubang utuh menghasilkan nilai aslinya, bukan teks.
  function nilaiAtribut(teks, data) {
    const m = teks.match(/^\{\{\s*([^}]+?)\s*\}\}$/);
    return m ? nilai(m[1], data) : isi(teks, data);
  }

  async function salin(simpul, data, induk) {
    if (simpul.nodeType === Node.TEXT_NODE) {
      induk.append(isi(simpul.data, data));
      return;
    }
    if (simpul.nodeType !== Node.ELEMENT_NODE) return;
    const tag = simpul.localName;
    if (tag === 'helmet') return;
    if (tag === 'sc-if') {
      if (nilaiAtribut(simpul.getAttribute('value'), data)) await salinAnak(simpul, data, induk);
      return;
    }
    if (tag === 'sc-for') {
      const nama = simpul.getAttribute('as');
      const daftar = nilaiAtribut(simpul.getAttribute('list'), data) ?? [];
      for (const [i, butir] of daftar.entries()) {
        await salinAnak(simpul, { ...data, [nama]: butir, $index: i }, induk);
      }
      return;
    }
    if (tag === 'dc-import') {
      const props = {};
      for (const { name, value } of simpul.attributes) {
        if (name === 'name' || name === 'hint-size') continue;
        props[name.replace(/-(\w)/g, (_, h) => h.toUpperCase())] = nilaiAtribut(value, data);
      }
      const wadah = document.createElement('div');
      wadah.style.display = 'contents';
      induk.append(wadah);
      await pasang(await muat(simpul.getAttribute('name')), props, wadah);
      return;
    }
    if (/^(sc|dc|x)-/.test(tag)) throw new Error(`Tag <${tag}> belum didukung perender.js`);
    const baru = document.createElementNS(simpul.namespaceURI, tag);
    for (const { name, value } of simpul.attributes) {
      if (/^on/i.test(name) || name.startsWith('hint-')) continue;
      const v = nilaiAtribut(value, data);
      if (v !== undefined && v !== null && v !== false) baru.setAttribute(name, v);
    }
    induk.append(baru);
    await salinAnak(simpul, data, baru);
  }

  async function salinAnak(simpul, data, induk) {
    for (const anak of simpul.childNodes) await salin(anak, data, induk);
  }

  function bacaKomponen(dok) {
    const kode = dok.querySelector('script[data-dc-script]')?.textContent ?? 'class Component extends DCLogic {}';
    return {
      templat: dok.querySelector('x-dc'),
      kepala: [...dok.querySelectorAll('helmet > *')],
      Kelas: new Function('DCLogic', `${kode}\nreturn Component;`)(DCLogic),
    };
  }

  async function muat(nama) {
    const jawab = await fetch(`./${nama}.dc.html`);
    if (!jawab.ok) throw new Error(`${nama}.dc.html tidak ada`);
    return bacaKomponen(new DOMParser().parseFromString(await jawab.text(), 'text/html'));
  }

  async function pasang({ templat, kepala, Kelas }, props, wadah) {
    for (const k of kepala) {
      if (![...document.head.children].some((ada) => ada.outerHTML === k.outerHTML)) {
        document.head.append(document.importNode(k, true));
      }
    }
    const komponen = new Kelas(props);
    komponen.props = props;
    komponen.componentDidMount?.();
    const gambar = async () => {
      const lembar = document.createDocumentFragment();
      await salinAnak(templat, komponen.renderVals(), lembar);
      wadah.replaceChildren(lembar);
    };
    await gambar();
    komponen.gambarUlang = gambar;
  }

  addEventListener('DOMContentLoaded', () => {
    const komponen = bacaKomponen(document);
    komponen.templat.remove();
    const wadah = document.createElement('div');
    document.body.prepend(wadah);
    window.desainSiap = pasang(komponen, {}, wadah);
  });
})();
