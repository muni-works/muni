import Link from "next/link";

import { MuniLogo } from "./MuniLogo";

export { MuniLogo };

interface HeaderProps {
  showSubtitle?: boolean;
}

export function Header({ showSubtitle = true }: HeaderProps) {
  return (
    <header className="site-header">
      <Link href="/" className="brand-link">
        <MuniLogo className="brand-logo" />
        <strong className="brand-name">MUNICIPAL ROBOTICS</strong>
      </Link>
      {showSubtitle && <p className="subtitle">Autonomous sidewalk maintenance</p>}
    </header>
  );
}
