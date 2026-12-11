const key = 'N';

export const getCreatePostShortcut = (platform: string) => {
  const isMac = /^Mac/i.test(platform);

  return {
    label: `${isMac ? 'Option' : 'Alt'} + Shift + ${key}`,
    matches: (event: KeyboardEvent) =>
      // Option can change the character reported by event.key on macOS.
      (event.code === 'KeyN' || (!event.code && event.key.toUpperCase() === key)) &&
      event.altKey &&
      event.shiftKey &&
      !event.ctrlKey &&
      !event.metaKey,
  };
};
