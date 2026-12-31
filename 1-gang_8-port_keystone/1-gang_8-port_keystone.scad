// based on https://www.thingiverse.com/thing:2866563
// Keystone receptacles on the lid use the HomeRacker keystone library
// (include <homeracker/models/keystone/lib/keystone.scad>).
// keystone_full() / keystone_pocket() is a snap-fit pocket cutter: the jack
// pushes in from the BACK of the plate and snaps in; the front face stays
// flush. It is used here inside diff("keystone") like the library's own
// examples (see homeracker/models/keystone/README.md).
include <homeracker/models/keystone/lib/keystone.scad>

x_inner = 75;
y_inner = 105;
z_inner = 35;

// Which one would you like to see?
part = "both"; // [box:Box only, top: Top cover only, both: Box and top cover]

// Size of your printer's nozzle in mm
nozzle_size = 0.4;

// Number of walls the print should have
number_of_walls = 3; // [1:5]

// Tolerance (use 0.2 for FDM)
tolerance = 0.2; // [0.1:0.1:0.4]

// Outer x dimension in mm
x=x_inner+2*number_of_walls*nozzle_size+2*3*nozzle_size;

// Outer y dimension in mm
y=y_inner+2*number_of_walls*nozzle_size+2*3*nozzle_size;

// Outer z dimension in mm
z=z_inner+2*number_of_walls*nozzle_size+2*3*nozzle_size;

// Radius for rounded corners in mm
radius=4; // [1:20]

// Keystone layout (jacks are rotated 90 degrees)
keystone_columns = 2;
keystone_rows = 4;

/* Hidden */
$fn=100;

wall_thickness=nozzle_size*number_of_walls;
hook_thickness = 3*nozzle_size;

top_cover_wall_thickness = hook_thickness + wall_thickness;

module bottom_box () {
    difference(){
        // Solid box
        linear_extrude(z-wall_thickness){
            minkowski(){
                square([x-radius*2,y-radius*2], center=true);
                circle(radius);
            }
        }
        
        // Hollow out
        translate([0,0,wall_thickness]) linear_extrude(z){
            minkowski(){
                square([x-radius*2-wall_thickness*2+wall_thickness*2,y-radius*2-wall_thickness*2+wall_thickness*2], center=true);
                circle(radius-wall_thickness);
            }
        }
        
        // 1-gang cutout and screw holes
        translate([0, 41.67, 0]) cylinder(10, 2, 2);
        translate([0, -41.67, 0]) cylinder(10, 2, 2);
        translate([0, 0, 0]) cube([49, 72, 10], center=true);
    }
    left_hook(); // left hook
    rotate([180,180,0]) left_hook(); // right hook
    front_hook(); // front hook
    rotate([180,180,0]) front_hook(); // back hook
    // TODO: hooks on the other two sides
}

module left_hook () {    
    translate([(x-2*wall_thickness)/2,-y/2+radius*2,z-wall_thickness]) rotate([0,90,90]) {
        difference(){
            linear_extrude(y-2*radius*2){
    polygon(points=[[0,0],[2*hook_thickness,0],[hook_thickness,hook_thickness]]);
        }
             translate([hook_thickness, hook_thickness, 0]) rotate([45,0,0]) cube(2*hook_thickness, center=true);
             translate([hook_thickness, hook_thickness, y-2*radius*2]) rotate([45,0,0]) cube(2*hook_thickness, center=true);        
        }
    }
}
    

module front_hook () {
    translate([(-x+4*radius)/2,-y/2+wall_thickness,z-wall_thickness]) rotate([90,90,90]) {
        difference(){
        linear_extrude(x-2*radius*2){
    polygon(points=[[0,0],[2*hook_thickness,0],[hook_thickness,hook_thickness]]);
    }
             translate([hook_thickness, hook_thickness, 0]) rotate([45,0,0]) cube(2*hook_thickness, center=true);
             translate([hook_thickness, hook_thickness, x-2*radius*2]) rotate([45,0,0]) cube(2*hook_thickness, center=true);
        }
    }
}


module right_grove () {
    translate([-tolerance/2+(x-2*wall_thickness)/2,-y/2+radius,wall_thickness+hook_thickness*2]) rotate([0,90,90]) linear_extrude(y-2*radius) {
        polygon(points=[[0,0],[2*hook_thickness,0],[hook_thickness,hook_thickness]]);
    }
}


module front_grove () {
    translate([(-x+2*radius)/2,-y/2+wall_thickness+tolerance/2,wall_thickness+hook_thickness*2]) rotate([90,90,90]) linear_extrude(x-2*radius){
    polygon(points=[[0,0],[2*hook_thickness,0],[hook_thickness,hook_thickness]]);
    }
}

module top_cover (anchor=BOTTOM, spin=0, orient=UP) {
    h = wall_thickness+hook_thickness*2;

    attachable(anchor, spin, orient, size=[x,y,h]) {
        // 1st child: the geometry, centered on the origin
        down(h/2) union() {
                // Top face
                linear_extrude(wall_thickness){
                    minkowski(){
                        square([x-radius*2,y-radius*2], center=true);
                        circle(radius);
                    }
                }
    
                difference(){
                    // Wall of top cover
                    linear_extrude(wall_thickness+hook_thickness*2){
                        minkowski(){
                            square([x-radius*2-wall_thickness*2-tolerance+wall_thickness*2,y-radius*2-wall_thickness*2-tolerance+wall_thickness*2], center=true);
                            circle(radius-wall_thickness);
                        }
                    }
        
                    // Hollow out
                    // TODO: If radius is very small, still hollow out

                    translate([0,0,wall_thickness]) linear_extrude(z){
                        minkowski(){
                            square([x-radius*2-wall_thickness*2-2*top_cover_wall_thickness-tolerance+wall_thickness*2+top_cover_wall_thickness*2,y-radius*2-wall_thickness*2-2*top_cover_wall_thickness-tolerance+wall_thickness*2+top_cover_wall_thickness*2], center=true);
                        circle(radius-wall_thickness-top_cover_wall_thickness);
                        }
                    }
                    right_grove();
                    rotate([180,180,0]) right_grove();
                    front_grove();
                    rotate([180,180,0])  front_grove();
                }
        }
        // 2nd child: whatever is attached to top_cover() { ... }
        children();
    }
}

module top_cover_with_keystone() {
    // Center-to-center distance between jacks, spread evenly over the inner area
    pitch = [x_inner/keystone_columns, y_inner/keystone_rows];

    diff("keystone")
    top_cover() {
        // BOTTOM (z=0) is the outer face of the lid: the jack fronts sit flush there
        position(BOTTOM)
            up(get_ks_depth_outer()/2)
                grid_copies(n=[keystone_columns, keystone_rows], spacing=pitch)
                    xrot(90) keystone_pocket(yrot=90, panel_depth=15);
    }
}

// left_hook();
print_part();

module print_part() {
	if (part == "box") {
		bottom_box();
	} else if (part == "top") {
        top_cover_with_keystone();
	} else if (part == "both") {
		both();
	} else {
		both();
	}
}

module both() {
	translate([0,-(y/2+wall_thickness),0]) bottom_box();
    translate([0,+(y/2+wall_thickness),0]) top_cover_with_keystone();
}