// Load the installed browser-compatible Io VM directly as an ES module.
import { Io } from './node_modules/@iolanguage/io/src/index.js';

const output = document.querySelector('#output');

try {
  // Resolve the Io program relative to this module, not the current page URL.
  // Fetch requires the template to be served over HTTP rather than opened as a file.
  const response = await fetch(new URL('./main.io', import.meta.url));
  if (!response.ok) throw new Error(`Could not load main.io: ${response.status}`);

  // Load the WebAssembly VM, then stream the program's output into the page.
  const io = await Io.load();
  try {
    // Execute the fetched Io source and await its completion and status.
    // onOutput receives printed text as it is produced; appending it to the
    // page makes Io's output visible instead of only collecting it in the result.
    const { status } = await io.eval(await response.text(), {
      onOutput: (text) => { 
        //output.textContent += text; 
        console.log(text);
      },
    });
    // Io reports execution failures through its status rather than throwing.
    if (status !== 0) throw new Error(`Io program failed with status ${status}`);
  } finally {
    // Release the VM whether the program succeeds or fails.
    io.dispose();
  }
} catch (error) {
  // Show startup and execution errors on the page and in developer tools.
  output.textContent += `Error: ${error.message}\n`;
  console.error(error);
}
