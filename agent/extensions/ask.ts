export default function (pi) {
  pi.registerCommand("ask", {
    description: "Ask a question without modifying anything",
    handler: async (args, ctx) => {
      pi.sendUserMessage(
        `Answer the following question directly and concisely. Explain only what is necessary to answer it. Do not modify files, execute commands, or make changes to the project.
        
${args}`
      );
    },
  });
}