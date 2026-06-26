/**
 * Microsoft 365 Platform Administration Lab — Portfolio Site
 *
 * GitHub repo (create and push before live GitHub links work):
 *   https://github.com/Eskinder185/m365-platform-administration-lab
 *
 * Local preview: run server from m365-platform-administration-lab/ (not website/)
 *   python -m http.server 8080
 *   Open http://localhost:8080/website/
 */
const GITHUB_USER = 'Eskinder185';
const GITHUB_REPO = 'Microsoft365Platform-';
const GITHUB_BRANCH = 'main';
const GITHUB_SUBPATH = 'm365-platform-administration-lab';

function isLocalPreview() {
  const host = window.location.hostname;
  return host === 'localhost' || host === '127.0.0.1' || host === '';
}

function buildRepoUrl(path) {
  const repoRoot = `https://github.com/${GITHUB_USER}/${GITHUB_REPO}`;
  const contentRoot = `${repoRoot}/tree/${GITHUB_BRANCH}/${GITHUB_SUBPATH}`;

  if (isLocalPreview()) {
    if (!path) return '../';
    return `../${path}`;
  }

  if (!path) return contentRoot;

  const cleanPath = path.replace(/^\//, '').replace(/\/$/, '');
  if (path.endsWith('/') || !cleanPath.includes('.')) {
    return `${contentRoot}/${cleanPath}`;
  }

  return `${repoRoot}/blob/${GITHUB_BRANCH}/${GITHUB_SUBPATH}/${cleanPath}`;
}

document.addEventListener('DOMContentLoaded', () => {
  applyRepoLinks();
  initNavigation();
  initScrollSpy();
  setFooterYear();
  showPreviewNotice();
});

function applyRepoLinks() {
  document.querySelectorAll('[data-repo-path]').forEach((el) => {
    const path = el.getAttribute('data-repo-path');
    if (path !== null && path !== '') {
      el.href = buildRepoUrl(path);
    }
  });

  const githubBtn = document.getElementById('btn-github');
  if (githubBtn) {
    githubBtn.href = buildRepoUrl('');
  }

  const githubFooter = document.getElementById('btn-github-footer');
  if (githubFooter) {
    githubFooter.href = buildRepoUrl('');
  }
}

function showPreviewNotice() {
  if (!isLocalPreview()) return;

  const notice = document.createElement('div');
  notice.className = 'preview-notice';
  notice.innerHTML =
    '<strong>Local preview:</strong> Documentation links open files in this project. ' +
    'GitHub links work after you publish ' +
    `<a href="${buildRepoUrl('')}" target="_blank" rel="noopener">github.com/${GITHUB_USER}/${GITHUB_REPO}</a>.`;
  document.body.prepend(notice);
}

function initNavigation() {
  const toggle = document.querySelector('.nav-toggle');
  const nav = document.querySelector('.site-nav');
  const links = document.querySelectorAll('.site-nav a');

  if (toggle && nav) {
    toggle.addEventListener('click', () => {
      const isOpen = nav.classList.toggle('is-open');
      toggle.setAttribute('aria-expanded', isOpen);
    });
  }

  links.forEach((link) => {
    link.addEventListener('click', () => {
      nav?.classList.remove('is-open');
      toggle?.setAttribute('aria-expanded', 'false');
    });
  });
}

function initScrollSpy() {
  const sections = document.querySelectorAll('section[id]');
  const navLinks = document.querySelectorAll('.site-nav a');

  if (!sections.length || !navLinks.length) return;

  const observer = new IntersectionObserver(
    (entries) => {
      entries.forEach((entry) => {
        if (entry.isIntersecting) {
          const id = entry.target.getAttribute('id');
          navLinks.forEach((link) => {
            link.classList.toggle(
              'active',
              link.getAttribute('href') === `#${id}`
            );
          });
        }
      });
    },
    { rootMargin: '-40% 0px -55% 0px', threshold: 0 }
  );

  sections.forEach((section) => observer.observe(section));
}

function setFooterYear() {
  const yearEl = document.getElementById('year');
  if (yearEl) {
    yearEl.textContent = new Date().getFullYear();
  }
}
