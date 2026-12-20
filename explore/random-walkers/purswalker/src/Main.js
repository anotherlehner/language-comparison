"use strict";

export const newP5Impl = (sketchCallback) => () => 
  new p5(sketchCallback);

export const setSetupImpl = (sketch) => (setupFn) => () => {
  sketch.setup = () => setupFn(sketch);
};

export const createCanvasImpl = (sketch, w, h) => {
  sketch.createCanvas(w, h);
};

export const backgroundImpl = (sketch, color, alpha) => {
  sketch.background(color, alpha);
};