import { MuniLogo } from "./MuniLogo";

export function Footer() {
  const year = new Date().getFullYear();

  return (
    <footer className="site-footer">
      <div className="site-footer-top">
        <a href="/" className="site-footer-brand" aria-label="Home">
          <MuniLogo className="site-footer-logo" />
        </a>

        <nav className="site-footer-links">
          <a href="/research/vision">Vision</a>
          <a href="/research">Research</a>
          <a href="/research/vision.pdf" target="_blank" rel="noopener noreferrer">PDF</a>
          <a href="https://github.com/muni-works/muni" target="_blank" rel="noopener noreferrer">Code</a>
          <a href="mailto:info@muni.works">Contact</a>
        </nav>
      </div>

      <div className="site-footer-bottom">
        <span>&copy; {year} Municipal Robotics</span>
        <span className="site-footer-sep">&middot;</span>
        <span>Cleveland, Ohio</span>
      </div>
    </footer>
  );
}
