import { execute } from '@7c/osascript';

async function toggleMusic() {
  try {
    await execute(`
      tell application "Music"
        if player state is playing then
          pause
        else
          play
        end if
      end tell
    `);
  } catch (error) {
    console.error('Failed to control Music app:', error);
  }
}
