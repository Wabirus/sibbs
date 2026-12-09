import Image from "next/image";
import Header from "@/components/Header";
import Hero from "@/components/Hero";
import Services from "@/components/Services";
import About from "@/components/About";
import Properties from "@/components/Properties";
import Testimonials from "@/components/Testimonials";
import Contact from "@/components/Contact";
import Footer from "@/components/Footer";

export default function Home() {
  return (
    <>
      <script
        type="application/ld+json"
        dangerouslySetInnerHTML={{
          __html: JSON.stringify({
            "@context": "https://schema.org",
            "@type": "RealEstateAgent",
            "name": "SIBBS Real Estate",
            "image": "https://wearesibbs.com/sibbs-logo-blue.jpg",
            "@id": "https://wearesibbs.com",
            "url": "https://wearesibbs.com",
            "telephone": "+254 7433 63186",
            "address": {
              "@type": "PostalAddress",
              "streetAddress": "Kwanza Twin Towers, G2 Eastern Bypass",
              "addressLocality": "Ruiru",
              "addressRegion": "Kiambu",
              "postalCode": "00232",
              "addressCountry": "KE"
            },
            "geo": {
              "@type": "GeoCoordinates",
              "latitude": -1.147,
              "longitude": 36.961
            },
            "openingHoursSpecification": {
              "@type": "OpeningHoursSpecification",
              "dayOfWeek": [
                "Monday",
                "Tuesday",
                "Wednesday",
                "Thursday",
                "Friday"
              ],
              "opens": "08:00",
              "closes": "17:00"
            },
            "sameAs": [
              "https://www.facebook.com/share/19xCcFC879/",
              "https://www.instagram.com/wearesibbs?obrf=a2FwYWhtd2htendw"
            ]
          }),
        }}
      />
      <Header />
      <Hero />
      <Services />
      <About />
      <Properties />
      <section className="py-12 bg-gray-50">
        <div className="max-w-7xl mx-auto flex flex-col sm:flex-row items-center justify-between p-6 gap-6 border border-primary/10 rounded-xl">
          <h3 className="text-xl font-bold text-primary">Financing available</h3>
          <div className="flex items-center gap-4">
            <Image src="/images/kcb-group-plc-logo.webp" alt="KCB Logo" width={80} height={30} style={{ objectFit: 'contain' }} />
            <div className="w-px h-8 bg-gray-300" />
            <Image src="/images/ncba-logo.jpg" alt="NCBA Logo" width={70} height={40} style={{ objectFit: 'contain' }} />
            <span className="ml-1 text-sm font-bold text-gray-400">Official Partners</span>
          </div>
        </div>
      </section>
      <Testimonials />
      <Contact />
      <Footer />
      <a
        href="https://wa.me/254743363186?text=Hello%20SIBBS%20Real%20Estate%2C%20I%20would%20like%20to%20inquire%20about%20your%20properties."
        target="_blank"
        rel="noopener noreferrer"
        aria-label="Chat on WhatsApp (+254 7433 63186)"
        title="Chat on WhatsApp (+254 7433 63186)"
        className="fixed bottom-6 right-6 z-50 flex h-14 w-14 items-center justify-center rounded-full bg-[#25D366] text-white shadow-xl shadow-black/20 transition-all duration-300 hover:scale-110 hover:bg-[#1ebe5d]"
      >
        <i className="fab fa-whatsapp text-3xl" aria-hidden="true" />
      </a>
    </>
  );
}
