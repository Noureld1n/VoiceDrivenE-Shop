import React, { useState, useEffect } from 'react';
import { AiOutlineArrowLeft, AiOutlineArrowRight } from 'react-icons/ai';

const HerroBanner = () => {
  const [currentSlide, setCurrentSlide] = useState(0);
  const [isAutoplay, setIsAutoplay] = useState(true);
  // Slideshow data with home-assets images
  const slides = [
    {
      id: 1,
      image: '/home-assets/1000064772.jpg',
      title: 'Shop the whole store by voice',
      subtitle: 'Hands-free',
      description: 'Say a category, a product number or "check out". The store keeps listening while the mic is on.',
      buttonText: 'See how it works',
      buttonLink: '/#voice-guide'
    },
    {
      id: 2,
      image: '/home-assets/1000064773.jpg',
      title: 'Shopping that needs no hands',
      subtitle: 'Accessible by design',
      description: 'Search, open products and place an order with your voice alone.',
      buttonText: 'See how it works',
      buttonLink: '/#voice-guide'
    },
    {
      id: 3,
      image: '/home-assets/1000064774.jpg',
      title: 'Say the number on the card',
      subtitle: 'Item three, add',
      description: 'Every product has a number. Say "item three" to open it and "add" to put it in your cart.',
      buttonText: 'Browse products',
      buttonLink: '/#shop-products'
    },
    {
      id: 4,
      image: '/home-assets/1000064778.jpg',
      title: 'From cart to order by voice',
      subtitle: 'Shopping, check out',
      description: 'Say "shopping" to open your cart and "check out" to place the order.',
      buttonText: 'See how it works',
      buttonLink: '/#voice-guide'
    },
    {
      id: 5,
      image: '/home-assets/1000064779.jpg',
      title: 'Electronics, groceries and wearings',
      subtitle: 'Three departments',
      description: 'Say "electronics" or pick a category to jump straight to it.',
      buttonText: 'Shop by category',
      buttonLink: '/#shop-categories'
    }
  ];

  // Auto-play functionality
  useEffect(() => {
    if (!isAutoplay) return;

    const interval = setInterval(() => {
      setCurrentSlide((prev) => (prev + 1) % slides.length);
    }, 5000); // Change slide every 5 seconds

    return () => clearInterval(interval);
  }, [isAutoplay, slides.length]);

  const nextSlide = () => {
    setCurrentSlide((prev) => (prev + 1) % slides.length);
  };

  const prevSlide = () => {
    setCurrentSlide((prev) => (prev - 1 + slides.length) % slides.length);
  };

  const goToSlide = (index) => {
    setCurrentSlide(index);
  };

  return (
    <div className="hero-slideshow-container">
      <div className="slideshow-wrapper">
        {slides.map((slide, index) => (
          <div
            key={slide.id}
            className={`slide ${index === currentSlide ? 'active' : ''}`}
          >
            <div className="slide-content">
              <div className="slide-text">
                <p className="slide-subtitle">{slide.subtitle}</p>
                <h1 className="slide-title">{slide.title}</h1>
                <p className="slide-description">{slide.description}</p>
                <button
                  type="button"
                  className="slide-button"
                  onClick={() => document.getElementById(slide.buttonLink.split('#')[1])?.scrollIntoView({ behavior: 'smooth' })}
                >
                  {slide.buttonText}
                </button>
              </div>
            </div>
            {/* Photos are square: shown whole in their own panel instead of cropped as a wide background */}
            <div className="slide-media" style={{ backgroundImage: `url(${slide.image})` }} />
          </div>
        ))}
      </div>

      {/* Navigation Arrows */}
      <button 
        className="nav-arrow nav-arrow-left" 
        onClick={prevSlide}
        onMouseEnter={() => setIsAutoplay(false)}
        onMouseLeave={() => setIsAutoplay(true)}
      >
        <AiOutlineArrowLeft />
      </button>
      <button 
        className="nav-arrow nav-arrow-right" 
        onClick={nextSlide}
        onMouseEnter={() => setIsAutoplay(false)}
        onMouseLeave={() => setIsAutoplay(true)}
      >
        <AiOutlineArrowRight />
      </button>

      {/* Dots Indicator */}
      <div className="dots-container">
        {slides.map((_, index) => (
          <button
            key={index}
            className={`dot ${index === currentSlide ? 'active' : ''}`}
            onClick={() => goToSlide(index)}
            onMouseEnter={() => setIsAutoplay(false)}
            onMouseLeave={() => setIsAutoplay(true)}
          />
        ))}
      </div>

      {/* Progress Bar */}
      <div className="progress-bar">
        <div 
          className="progress-fill"
          style={{ 
            width: `${((currentSlide + 1) / slides.length) * 100}%` 
          }}
        />
      </div>
    </div>
  );
};

export default HerroBanner;
