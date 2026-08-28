/* GNU GPLv3 LICENSE */

// Pito grandal
// ====================================================================

/* [Parámetros Xerais] */
// Resolución dos círculos e esferas
$fn = 60; // [30:10:180]

/* [Medidas do Pito (mm)] */
// Radio maior das esferas dos extremos
r_pito       = 10.0;  // [5.0:0.5:30.0]

// Radio da cintura
r_cintura    = 7.5;   // [3.0:0.5:25.0]

// Factor de achatamento vertical (0 -> 1)
achatamento  = 0.80;  // [0.10:0.05:1.00]

// Longo total do pito
longo        = 35.0;  // [30.0:1.0:60.0]

// grosor da parede da cámara de resonancia inferior
grosor_parede = 2;    // [1:0.1:5]

// achatamento da cámara de resonancia inferior
achatamento_camara_inferior = 0.7; // [0.10:0.05:1.00]

// achatamento da cámara de resonancia superior
achatamento_camara_superior = 0.8; // [0.10:0.05:1.00]

// radio do dedo
r_dedo = 10.0;  // [5.0:0.5:30.0]

// achatamento do dedo
achatamento_dedo = 0.8; // [0.10:0.05:1.00]

// posición dedo
pos_dedo = 14.2; // [10:0.1:30]

// diámetro de curva das gomas
diam_curva_gomas = 50; // [30:1:100]

// achatamento da curva das gomas. axustar co diametro par obter a curva axeitada.
achatamento_curva_gomas = 0.25; // [0.10:0.05:1.00]

// axuste de onde comeza a curva das gomas. Desplazar eixo.
axuste_eixo_gomas = 0; // [-10:1:10]

// diámetro goma
diam_goma = 2; // [1:0.1:5]

// distancia do eixo á goma
dist_eixo_goma = 3; // [0:0.1:10]

// Separación entre os buratos para a goma
separacion_buratos_goma = 10; // [5:1:15]



/* [Hidden] */
// Distancia de separación calculada (non modificable directamente)
distancia_separacion = (longo - 3 * r_pito - 2 * r_cintura) / 2;
echo("Distancia de separación (mm):", distancia_separacion);

module pito_base() {
    difference(){
        intersection(){
            union() {
                // Cuncha principal
                scale([1, 1, achatamento]) {
                    hull() {
                        sphere(r = r_cintura); // esfera de cintura
                        translate([-(r_pito + r_cintura + distancia_separacion), 0, 0]) {
                            sphere(r = r_pito); // esfera de resonancia
                        }
                    }
                }
                // Palanca traseira, onde van as gomas
                scale([1, 1, achatamento]) {
                    hull() {
                        sphere(r = r_cintura); // esfera de cintura
                        translate([(r_pito + r_cintura + distancia_separacion), 0, 0]) {
                            sphere(r = r_pito); // esfera de resonancia
                        }
                    }
                }
            }
            // recorte na zona das gomas
            translate([-(r_pito + r_cintura + distancia_separacion), 0, 0]) { // centrado na esfera de resonancia
                cylinder(d = 2 * (longo - r_pito), h = longo * 2, center = true);
            }
        }
        translate([dist_eixo_goma, separacion_buratos_goma/2, 0]){
            cylinder(d=diam_goma, h=longo, center = true);
        }
        translate([dist_eixo_goma, -separacion_buratos_goma/2, 0]){
            cylinder(d=diam_goma, h=longo, center = true);
        }
    }
}

module medio_pito_inferior() {
    intersection() {
        difference() {
            // Corpo exterior
            pito_base();

            // Baleirado da cámara de resonancia (cuncha interior)
            scale([1, 1, achatamento_camara_inferior]) {
                hull() {
                    translate([-r_cintura / 2, 0, 0]) {
                        sphere(r = r_cintura - grosor_parede); // esfera de cintura
                    }
                    translate([-(r_pito + r_cintura + distancia_separacion), 0, 0]) {
                        sphere(r = r_pito - grosor_parede); // esfera de resonancia
                    }
                }
            }

            // Quitar o oco que encaixará no dedo
            translate([0, 0, -pos_dedo]) {
                rotate([0, 90, 0]) {
                    scale([achatamento_dedo, 1, 1]) {
                        cylinder(d = r_dedo * 2, h = longo * 2, center = true);
                    }
                }
            }
        }
        translate([axuste_eixo_gomas,0,0]){
            bloque_sobrante_inferior(); // esta intersección crea as curvas da parte traseira. Para que faga panca a goma.
        }
    }
}

module medio_pito_superior() {
    intersection() {
        difference() {
            pito_base();
            translate([0, 0, -longo]) {
                cube(longo*2, center = true);
            }
            
            // Baleirado da cámara de resonancia (cuncha interior)
            scale([1, 1, achatamento_camara_superior]) {
                hull() {
                    translate([-r_cintura / 2, 0, 0]) {
                        sphere(r = r_cintura - grosor_parede); // esfera de cintura
                    }
                    translate([-(r_pito + r_cintura + distancia_separacion), 0, 0]) {
                        sphere(r = r_pito - grosor_parede); // esfera de resonancia
                    }
                }
            } 

            // Rebaixe en cuncha superior como adorno
            translate([longo/2, 0, pos_dedo]) {
                rotate([0, 90, 0]) {
                    scale([achatamento, 1, 1]) {
                        cylinder(d = r_pito*2, h = longo, center = true);
                    }
                }
            }
        }
        translate([axuste_eixo_gomas,0,0]){
            bloque_sobrante_superior(); // Esta intersección crea as curvas superiores do pito base onde irán as gomas.
        }
    }
}

module bloque_sobrante_superior() {
    union(){
        translate([-longo,-longo/2,0]){
            cube(longo);
        }
        scale([1, 1, achatamento_curva_gomas]){
            translate([0,0,diam_curva_gomas/2]){
                rotate([90,0,0]){
                    cylinder(d=diam_curva_gomas,h=longo, center = true);
                }
            }
        }
    }
}

module bloque_sobrante_inferior() {
    scale([1,1,-1]){
        bloque_sobrante_superior();
    }
}

translate([0,-12,0]){
    rotate([180,0,0]){
        medio_pito_inferior();
    }
}
translate([0,12,0]){
    medio_pito_superior();
}