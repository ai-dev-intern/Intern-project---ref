const key = 'N';

export const getCreatePostShortcut = (platform: string) => {
  const isMac = /^Mac/i.test(platform);

  return {
    label: `${isMac ? 'Cmd' : 'Ctrl'} + ${key}`,
    matches: (event: KeyboardEvent) =>
      event.key.toUpperCase() === key &&
      (isMac ? event.metaKey && !event.ctrlKey : event.ctrlKey && !event.metaKey) &&
      !event.shiftKey &&
      !event.altKey,
  };
};
