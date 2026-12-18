/* Save Poor - small helpers shared by every page */
(function () {
  // Dashboard menu toggle on small screens
  var toggle = document.querySelector('.nav-toggle');
  if (toggle) {
    toggle.addEventListener('click', function () {
      var bar = document.getElementById('sidebar');
      var open = bar.classList.toggle('is-open');
      toggle.setAttribute('aria-expanded', open ? 'true' : 'false');
      toggle.textContent = open ? 'Close' : 'Menu';
    });
  }

  // Dismiss the flash message
  document.addEventListener('click', function (e) {
    if (e.target.closest('.flash-close')) {
      e.target.closest('.flash').remove();
    }
  });

  // Stories: load the YouTube player only when someone presses play
  document.addEventListener('click', function (e) {
    var btn = e.target.closest('.story-play');
    if (!btn) return;
    var id = btn.getAttribute('data-video-id');
    if (!/^[A-Za-z0-9_-]{11}$/.test(id)) return;
    var frame = document.createElement('iframe');
    frame.src = 'https://www.youtube-nocookie.com/embed/' + id + '?autoplay=1&rel=0';
    frame.title = btn.getAttribute('data-video-title') || 'Save Poor video';
    frame.allow = 'autoplay; encrypted-media; picture-in-picture; fullscreen';
    frame.allowFullscreen = true;
    frame.referrerPolicy = 'strict-origin-when-cross-origin';
    btn.parentNode.replaceChild(frame, btn);
    frame.focus();
  });

  // Demo payment: show the "simulated" confirmation instead of opening a UPI app
  document.addEventListener('click', function (e) {
    var btn = e.target.closest('[data-demo-pay-button]');
    if (!btn) return;
    var box = btn.closest('[data-demo-pay]');
    var done = box.parentNode.querySelector('.demo-done');
    box.hidden = true;
    done.hidden = false;
    done.focus && done.setAttribute('tabindex', '-1');
    done.focus();
  });

  // Ask before deleting a record
  document.addEventListener('click', function (e) {
    var btn = e.target.closest('[data-confirm]');
    if (btn && !window.confirm(btn.getAttribute('data-confirm'))) {
      e.preventDefault();
    }
  });
})();
