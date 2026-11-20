export default function (pi) {
  pi.registerCommand("exit", {
    description: "Quit Pi",
    handler: async (_args, ctx) => {
      ctx.shutdown();
    },
  });
}
