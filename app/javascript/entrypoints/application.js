// @ts-check

// This file is automatically compiled by Vite, along with any other files
// present in this directory. You're encouraged to place your actual application logic in
// a relevant structure within app/javascript and only use these pack files to reference
// that code so it'll be compiled.

import '~/styles/application.css';

import { createApp, h } from 'vue';

import { router, createInertiaApp } from '@inertiajs/vue3';
import { init, track } from '@plausible-analytics/tracker';

/** @param {string} name */
const metaContent = (name) =>
  /** @type {HTMLMetaElement} */ (
    document.querySelector(`meta[name="${name}"]`)
  ).content;

const plausibleUrl = metaContent('plausible-url');
if (plausibleUrl) {
  init({
    domain: metaContent('app-host'),
    endpoint: `${plausibleUrl}/api/event`,
    autoCapturePageviews: false,
    outboundLinks: true,
  });

  router.on('navigate', () => {
    track('pageview', {});
  });
}

import * as Routes from '@/routes.js';

/** @type {Record<string, { default: import('vue').DefineComponent }>} */
const pages = import.meta.glob('../Pages/**/*.vue', { eager: true });

createInertiaApp({
  resolve: (name) => {
    const component = pages[`../Pages/${name}.vue`];
    if (!component)
      throw new Error(
        `Unknown page ${name}. Is it located under Pages with a .vue extension?`,
      );

    return component;
  },

  title: (title) => (title ? `${title} - Ping CRM` : 'Ping CRM'),

  setup({ el, App, props, plugin }) {
    const vueApp = createApp({
      render: () => h(App, props),
    });
    vueApp.config.globalProperties.$routes = Routes;
    vueApp.use(plugin).mount(el);
  },
});
