const { test, expect } = require('@playwright/test');

test.describe('StartPage Web Build', () => {
  test('Page loads successfully with canvas', async ({ page }) => {
    await page.goto('http://localhost:8080');
    
    // Wait for Flutter canvas to appear
    await page.waitForSelector('canvas', { timeout: 10000 });
    
    // Verify the canvas exists (Flutter renders here)
    const canvas = page.locator('canvas');
    await expect(canvas).toBeVisible();
  });

  test('Page has correct HTML title', async ({ page }) => {
    await page.goto('http://localhost:8080');
    await expect(page).toHaveTitle('flutter_application_cooklogic');
  });
});
