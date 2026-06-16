 

initSelection();
createEquipotentials();

createVectorField();


addCharge(500);

addCharge(-500);

drawField();
function animate(){
    updateGlobalInfo();

if (selectedCharge) {
    updateSelectedInfo();
}
    requestAnimationFrame(
        animate
    );
   

    flowOffset += 0.001;

    if(flowOffset > 1){
        flowOffset = 0;
    }

    updateVectorField();

    renderer.render(
        scene,
        camera
    );
}

animate();
animate();

window.addEventListener(
"resize",
()=>{

camera.aspect =
window.innerWidth/
window.innerHeight;

camera.updateProjectionMatrix();

renderer.setSize(
window.innerWidth,
window.innerHeight
);

}
);