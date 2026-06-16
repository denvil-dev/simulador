function updateGlobalInfo() {

    const totalCharges = window.charges.length;

    let totalCharge = 0;

 for (const c of window.charges) {
    totalCharge += (c.userData?.value ?? 0);
}

    document.getElementById("globalInfo").innerHTML = `
        <p><b>Cargas:</b> ${totalCharges}</p>
        <p><b>Carga total:</b> ${totalCharge.toFixed(2)} μC</p>
    `;
}

let selectedCharge = null;

function selectCharge(id) {
    selectedCharge = window.charges.find(c => c.userData.id === id);

    if (!selectedCharge) return;

    updateSelectedInfo();
}

function updateSelectedInfo() {

    if (!selectedCharge) return;

    const p = selectedCharge.position;

    document.getElementById("selectedInfo").innerHTML = `
        <p><b>ID:</b> ${selectedCharge.userData.id}</p>
        <p><b>Valor:</b> ${selectedCharge.userData.value} μC</p>
        <p><b>Posición:</b></p>
        <p>x: ${p.x.toFixed(2)}</p>
        <p>y: ${p.y.toFixed(2)}</p>
        <p>z: ${p.z.toFixed(2)}</p>
    `;
}

window.updateGlobalInfo = updateGlobalInfo;
window.selectCharge = selectCharge;
window.updateSelectedInfo = updateSelectedInfo;