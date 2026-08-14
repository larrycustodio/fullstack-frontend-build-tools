// Step 0 - no modules, no build step, no tooling.
// Every name in this file is a global. That is the problem we start with.

var sellButton = document.getElementById("sell");
var tally = document.getElementById("tally");
var sold = 0;

sellButton.addEventListener("click", function () {
  sold = sold + 1;
  tally.textContent = sold + " dogs sold today";
});
