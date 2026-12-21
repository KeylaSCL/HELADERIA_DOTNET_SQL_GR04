document.addEventListener("DOMContentLoaded", function () {
    function todos(selector, accion) { document.querySelectorAll(selector).forEach(accion); }

    // Tipo y tamaño de las imagenes (el servidor vuelve a validarlo)
    todos("input[data-imagen]", function (campo) {
        campo.addEventListener("change", function () {
            var archivo = campo.files[0];
            if (!archivo) return;
            if (!/\.(jpe?g|png)$/i.test(archivo.name) || archivo.size > 5 * 1024 * 1024) {
                alert("La imagen debe ser JPG o PNG y no superar los 5 MB.");
                campo.value = "";
            }
        });
    });

    // Vista previa de la foto elegida
    todos("input[data-vista]", function (campo) {
        var marco = document.getElementById(campo.dataset.vista), vacio = marco.textContent;
        campo.addEventListener("change", function () {
            marco.textContent = campo.files[0] ? "" : vacio;
            if (!campo.files[0]) return;
            var img = document.createElement("img");
            img.alt = "Vista previa";
            img.src = URL.createObjectURL(campo.files[0]);
            marco.appendChild(img);
        });
    });

    todos("form[data-confirmar]", function (formulario) {
        formulario.addEventListener("submit", function (e) {
            if (!confirm(formulario.dataset.confirmar)) e.preventDefault();
        });
    });

    // Listados que se actualizan al cambiar el filtro
    todos("form[data-autoenviar] select", function (lista) {
        lista.addEventListener("change", function () { lista.form.submit(); });
    });

    // Ventana emergente de modificacion
    todos("[data-ventana]", function (boton) {
        boton.addEventListener("click", function () {
            var ventana = document.getElementById(boton.dataset.ventana);
            Object.keys(boton.dataset).forEach(function (clave) {
                var campo = ventana.querySelector("[name='" + clave + "']");
                if (campo) campo.value = boton.dataset[clave];
            });
            ventana.showModal();
        });
    });
    todos("[data-cerrar]", function (boton) {
        boton.addEventListener("click", function () { boton.closest("dialog").close(); });
    });

    // Listas Disponibles / Asignados
    todos("[data-mover]", function (boton) {
        boton.addEventListener("click", function () {
            var ids = boton.dataset.mover.split(",");
            var origen = document.getElementById(ids[0]);
            var destino = document.getElementById(ids[1]);
            Array.from(origen.options).forEach(function (o) {
                if (boton.hasAttribute("data-todos") || o.selected) { o.selected = false; o.hidden = false; destino.appendChild(o); }
            });
        });
    });
    todos("[data-filtrar]", function (campo) {
        campo.addEventListener("input", function () {
            var texto = campo.value.toLowerCase();
            Array.from(document.getElementById(campo.dataset.filtrar).options).forEach(function (o) {
                o.hidden = o.text.toLowerCase().indexOf(texto) < 0;
                if (o.hidden) o.selected = false;
            });
        });
    });
    var traspaso = document.getElementById("traspaso");
    if (traspaso) traspaso.addEventListener("submit", function () {
        Array.from(document.getElementById("asignados").options).forEach(function (o) { o.selected = true; });
    });

    // Opciones por perfil: marcar un grupo completo y filtrar
    todos("[data-grupo]", function (casilla) {
        var hijas = Array.from(casilla.closest(".grupo").querySelectorAll("input[name=opciones]"));
        function reflejar() { casilla.checked = hijas.every(function (h) { return h.checked; }); }
        reflejar();
        casilla.addEventListener("change", function () {
            hijas.forEach(function (h) { if (!h.disabled) h.checked = casilla.checked; });
        });
        hijas.forEach(function (h) { h.addEventListener("change", reflejar); });
    });
    todos("[data-filtrar-opciones]", function (campo) {
        campo.addEventListener("input", function () {
            var texto = campo.value.toLowerCase();
            todos(".grupo label.fila", function (fila) { fila.hidden = fila.textContent.toLowerCase().indexOf(texto) < 0; });
            todos(".categoria-opciones, .grupo", function (bloque) { bloque.hidden = !bloque.querySelector("label.fila:not([hidden])"); });
        });
    });

    // Pedido con varios helados: agregar, quitar y renumerar (Items[0], Items[1]...)
    var contenedor = document.getElementById("helados");
    var resumen = document.getElementById("mi-pedido");
    var actualizar = function () {
        if (!resumen) return;
        var partes = Array.from(contenedor.querySelectorAll(".helado-item")).map(function (h, n) {
            var elegidos = Array.from(h.querySelectorAll(".opcion input:checked"))
                .map(function (c) { return c.parentNode.textContent.trim(); });
            return elegidos.length ? (n + 1) + ") " + elegidos.join(" + ") : "";
        }).filter(Boolean);
        resumen.textContent = partes.length ? partes.join("  |  ") : "Elige un sabor y un cono";
    };
    if (contenedor) {
        var renumerar = function () {
            var bloques = contenedor.querySelectorAll(".helado-item");
            bloques.forEach(function (bloque, n) {
                bloque.querySelector("[data-numero]").textContent = "Helado " + (n + 1);
                bloque.querySelectorAll("input").forEach(function (campo) {
                    campo.name = campo.name.replace(/^Items\[[^\]]*\]/, "Items[" + n + "]");
                });
                bloque.querySelector(".quitar-helado").hidden = bloques.length === 1;
            });
            actualizar();
        };
        document.getElementById("agregar-helado").addEventListener("click", function () {
            var copia = document.getElementById("plantilla-helado").content.cloneNode(true);
            contenedor.appendChild(copia);
            renumerar();
            contenedor.lastElementChild.scrollIntoView({ behavior: "smooth", block: "start" });
        });
        contenedor.addEventListener("click", function (e) {
            var boton = e.target.closest(".quitar-helado");
            if (!boton) return;
            boton.closest(".helado-item").remove();
            renumerar();
        });
        renumerar();
    }
    document.addEventListener("change", actualizar);
    actualizar();

    // Contadores de permisos por grupo y en total
    var total = document.getElementById("total-permisos");
    if (total) {
        var contar = function () {
            var suma = 0, todas = 0;
            todos(".grupo", function (grupo) {
                var casillas = grupo.querySelectorAll("input[name=opciones]");
                var marcadas = grupo.querySelectorAll("input[name=opciones]:checked").length;
                grupo.querySelector("[data-contador]").textContent = marcadas + "/" + casillas.length;
                suma += marcadas; todas += casillas.length;
            });
            total.textContent = suma + " de " + todas + " opciones activas";
        };
        document.addEventListener("change", contar);
        contar();
    }

    // Pestañas del detalle
    todos("[data-pestana]", function (boton) {
        boton.addEventListener("click", function () {
            todos("[data-pestana]", function (b) { b.classList.toggle("activa", b === boton); });
            todos(".pestana", function (s) { s.hidden = s.id !== boton.dataset.pestana; });
        });
    });
});
