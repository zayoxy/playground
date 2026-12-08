#include <math.h>
#include <stdio.h>
#include <stdlib.h>

// Inpsired by this video: https://www.youtube.com/watch?v=ONack5-OXvI

// Shape "abstract class"

typedef struct Shape {
  // Function pointer named area that takes in a union Shape* as parameter
  // Will be the virtual method
  double (*area)(const struct Shape *);
} Shape;

// End

// Circle "class"

typedef struct {
  Shape base;
  double radius;
} Circle;

// Remainder: "static" in this context means that the function is only visible
// within this file.

// Overriden "virtual method"
static double circleArea(const Shape *sPtr) {
  const Circle *c = (const Circle *)sPtr;
  return c->radius * c->radius * M_PI;
}

// Constructor
static Circle *constructCircle(double radius) {
  Circle *c = (Circle *)malloc(sizeof(Circle));

  c->base.area =
      circleArea; // Set the area function pointer to the correct function
  c->radius = radius;

  return c;
}

// End

// Rectangle "class"

typedef struct {
  Shape base;
  double width;
  double height;
} Rectangle;

// Overriden "virtual method"
static double rectangleArea(const Shape *sPtr) {
  const Rectangle *r = (const Rectangle *)sPtr;

  return r->width * r->height;
}

// Rectangle "constructor"
static Rectangle *constructRectangle(double width, double height) {
  Rectangle *r = (Rectangle *)malloc(sizeof(Rectangle));

  r->base.area =
      rectangleArea; // Set the area function pointer to the correct function
  r->width = width;
  r->height = height;

  return r;
}

// End

int main(void) {
  Shape *shapes[] = {
      (Shape *)constructCircle(2),
      (Shape *)constructRectangle(3.5, 2.0),
  };

  size_t numShapes = sizeof(shapes) / sizeof(Shape);

  printf("Number of shapes: %zu\n", numShapes);

  for (int i = 0; i < numShapes; i++) {
    printf("shapes[%d] area = %.2lf\n", i,
           shapes[i]->area(shapes[i])); // Call shape "virtual method"
    free(shapes[i]);
  }

  return 0;
}
