const fsPromises = require('fs').promises;
const process = require('process');

async function listFiles() {
    const currentDir = process.cwd();
    
    try {
        const contents = await fsPromises.readdir(currentDir);

        console.log(`--- Contents of Current Directory (${currentDir}): ---`);

        contents.sort().forEach((filename) => console.log(filename));

        console.log("------------------------------------");

    } catch (error) {
        console.error(`Error reading directory: ${error.message}`);
    }
}

listFiles();