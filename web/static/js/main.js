/* main.js
   Consume la API Flask (/api/...) que a su vez consulta Oracle, y pinta
   el catalogo, el ranking y los planes en la pagina de inicio. */

async function getJSON(url) {
  const res = await fetch(url);
  if (!res.ok) throw new Error(`Error al consultar ${url}`);
  return res.json();
}

function tarjetaContenido(item) {
  return `
    <div class="card" title="${item.titulo}">
      <div class="card-poster">${item.titulo}</div>
      <div class="card-body">
        <p class="card-title">${item.titulo}</p>
        <p class="card-meta">${item.anio_lanzamiento} · ${item.duracion} min · ${item.clasificacion}</p>
        ${item.categorias ? `<span class="card-tag">${item.categorias}</span>` : ""}
      </div>
    </div>`;
}

function tarjetaPlan(plan) {
  return `
    <div class="card">
      <div class="card-poster">${plan.nombre_plan}</div>
      <div class="card-body">
        <p class="card-title">S/ ${plan.precio.toFixed(2)} / mes</p>
        <p class="card-meta">${plan.cantidad_pantallas} pantalla(s) · ${plan.calidad_video}</p>
      </div>
    </div>`;
}

async function cargarHero(catalogo) {
  if (!catalogo.length) return;
  const destacado = catalogo[0];
  document.getElementById("hero-title").textContent = destacado.titulo;
  document.getElementById("hero-desc").textContent = destacado.descripcion || "";
}

async function cargarCatalogo() {
  const catalogo = await getJSON("/api/catalogo");
  document.getElementById("row-catalogo").innerHTML = catalogo.map(tarjetaContenido).join("");
  cargarHero(catalogo);
}

async function cargarRanking() {
  const ranking = await getJSON("/api/ranking");
  const catalogo = await getJSON("/api/catalogo");
  const porId = Object.fromEntries(catalogo.map(c => [c.id_contenido, c]));
  const items = ranking.map(r => porId[r.id_contenido]).filter(Boolean);
  document.getElementById("row-ranking").innerHTML = items.map(tarjetaContenido).join("");
}

async function cargarPlanes() {
  const planes = await getJSON("/api/planes");
  document.getElementById("row-planes").innerHTML = planes.map(tarjetaPlan).join("");
}

document.addEventListener("DOMContentLoaded", () => {
  cargarCatalogo().catch(err => console.error(err));
  cargarRanking().catch(err => console.error(err));
  cargarPlanes().catch(err => console.error(err));
});
