// Lernseite Fachgespräch: alle Antworten auf- oder zuklappen; beim Drucken und mit ?alle=1 sind alle offen.
(function () {
  "use strict";
  var alle = document.querySelectorAll(".fragen details");
  function setzen(offen) { alle.forEach(function (d) { d.open = offen; }); }

  var auf = document.getElementById("alleAuf");
  var zu = document.getElementById("alleZu");
  if (auf) auf.addEventListener("click", function () { setzen(true); });
  if (zu) zu.addEventListener("click", function () { setzen(false); });

  window.addEventListener("beforeprint", function () { setzen(true); });
  if (new URLSearchParams(location.search).get("alle") === "1") setzen(true);
})();
