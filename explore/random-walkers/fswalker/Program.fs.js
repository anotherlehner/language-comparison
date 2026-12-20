
import { ofArray, toArray } from "./fable_modules/fable-library-js.5.17.0/List.js";
import { createAtom } from "./fable_modules/fable-library-js.5.17.0/Util.js";

export function randomChoice(choices) {
    return random(toArray(choices));
}

export const baseWidth = 160;

export const baseHeight = 120;

export const scaleFactor = 6;

export const screenWidth = baseWidth * scaleFactor;

export const screenHeight = baseHeight * scaleFactor;

export const bgColor = "#1a1c2c";

export const pixelColor = "#ff0044";

export const textColor = "#f4f4f4";

export let walkerX = createAtom(baseWidth / 2);

export let walkerY = createAtom(baseHeight / 2);

export function stepWalker() {
    walkerX(walkerX() + randomChoice(ofArray([-1, 0, 1])));
    walkerY(walkerY() + randomChoice(ofArray([-1, 0, 1])));
}

function setup() {
    createCanvas(screenWidth, screenHeight);
    background(bgColor);
    fill(textColor);
    textFont("monospace");
    textSize(scaleFactor * 8);
    text("Random Walker (F# + p5.js)", scaleFactor * 5, scaleFactor * 12);
}

function draw() {
    stepWalker();
    push();
    scale(scaleFactor);
    stroke(pixelColor);
    point(walkerX(), walkerY());
    pop();
}

window.setup = (() => {
    setup();
});

window.draw = (() => {
    draw();
});

