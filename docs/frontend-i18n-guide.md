# Frontend i18n Integration Guide

Quick integration guide for React + Axios to implement Arabic/English language switching.

## API Endpoints

```javascript
// Base URL
const API_BASE = 'http://localhost:3000/api/v1';

// Get available locales
GET /api/v1/locales

// Set session locale (temporary)
POST /api/v1/locales/set
Body: { "locale": "ar" | "en" }

// Set user preference (permanent, requires auth)
PATCH /api/v1/locales/user_preference
Body: { "locale": "ar" | "en" }
```

## React + Axios Implementation

### 1. Axios Configuration

```javascript
// api/client.js
import axios from 'axios';

const apiClient = axios.create({
  baseURL: 'http://localhost:3000/api/v1',
  headers: {
    'Content-Type': 'application/json',
  },
});

// Add language header to all requests
apiClient.interceptors.request.use((config) => {
  const locale = localStorage.getItem('locale') || 'en';
  config.headers['Accept-Language'] = locale;
  return config;
});

export default apiClient;
```

### 2. Language Service

```javascript
// services/languageService.js
import apiClient from '../api/client';

export const languageService = {
  // Get available locales
  getLocales: () => apiClient.get('/locales'),
  
  // Set session locale (temporary)
  setLocale: (locale) => apiClient.post('/locales/set', { locale }),
  
  // Set user preference (permanent)
  setUserPreference: (locale) => 
    apiClient.patch('/locales/user_preference', { locale }),
};
```

### 3. Language Context

```javascript
// contexts/LanguageContext.js
import React, { createContext, useContext, useState, useEffect } from 'react';
import { languageService } from '../services/languageService';

const LanguageContext = createContext();

export const useLanguage = () => useContext(LanguageContext);

export const LanguageProvider = ({ children }) => {
  const [locale, setLocale] = useState('en');
  const [isRTL, setIsRTL] = useState(false);

  useEffect(() => {
    // Get saved locale or default
    const savedLocale = localStorage.getItem('locale') || 'en';
    setLocale(savedLocale);
    setIsRTL(savedLocale === 'ar');
    
    // Apply direction to document
    document.dir = savedLocale === 'ar' ? 'rtl' : 'ltr';
  }, []);

  const changeLanguage = async (newLocale, isPermanent = false) => {
    try {
      if (isPermanent) {
        // For logged-in users
        await languageService.setUserPreference(newLocale);
      } else {
        // For session only
        await languageService.setLocale(newLocale);
      }
      
      setLocale(newLocale);
      setIsRTL(newLocale === 'ar');
      localStorage.setItem('locale', newLocale);
      document.dir = newLocale === 'ar' ? 'rtl' : 'ltr';
      
      // Reload page to apply new language
      window.location.reload();
    } catch (error) {
      console.error('Failed to change language:', error);
    }
  };

  return (
    <LanguageContext.Provider value={{
      locale,
      isRTL,
      changeLanguage,
      isArabic: locale === 'ar',
      isEnglish: locale === 'en'
    }}>
      {children}
    </LanguageContext.Provider>
  );
};
```

### 4. Language Switcher Component

```javascript
// components/LanguageSwitcher.js
import React from 'react';
import { useLanguage } from '../contexts/LanguageContext';

const LanguageSwitcher = ({ isPermanent = false }) => {
  const { locale, changeLanguage, isRTL } = useLanguage();

  const languages = [
    { code: 'en', name: 'English', flag: '🇺🇸' },
    { code: 'ar', name: 'العربية', flag: '🇸🇦' }
  ];

  return (
    <div className={`language-switcher ${isRTL ? 'rtl' : 'ltr'}`}>
      {languages.map((lang) => (
        <button
          key={lang.code}
          onClick={() => changeLanguage(lang.code, isPermanent)}
          className={locale === lang.code ? 'active' : ''}
        >
          {lang.flag} {lang.name}
        </button>
      ))}
    </div>
  );
};

export default LanguageSwitcher;
```

### 5. App Setup

```javascript
// App.js
import React from 'react';
import { LanguageProvider } from './contexts/LanguageContext';
import LanguageSwitcher from './components/LanguageSwitcher';
import './App.css';

function App() {
  return (
    <LanguageProvider>
      <div className="app">
        <header>
          <LanguageSwitcher isPermanent={true} />
        </header>
        {/* Your app content */}
      </div>
    </LanguageProvider>
  );
}

export default App;
```

### 6. CSS for RTL Support

```css
/* App.css */
.rtl {
  direction: rtl;
  text-align: right;
}

.ltr {
  direction: ltr;
  text-align: left;
}

.language-switcher {
  display: flex;
  gap: 10px;
}

.language-switcher button {
  padding: 8px 16px;
  border: 1px solid #ddd;
  background: white;
  cursor: pointer;
  border-radius: 4px;
}

.language-switcher button.active {
  background: #007bff;
  color: white;
}

/* RTL-specific styles */
.rtl .language-switcher {
  flex-direction: row-reverse;
}
```

## Usage Examples

### For Guest Users (Session Only)
```javascript
const { changeLanguage } = useLanguage();

// Temporary language change
changeLanguage('ar', false);
```

### For Logged-in Users (Permanent)
```javascript
const { changeLanguage } = useLanguage();

// Permanent language change (saved to user profile)
changeLanguage('ar', true);
```

### Automatic Detection
The API automatically detects language from:
1. URL parameter: `?locale=ar`
2. `Accept-Language` header (sent by Axios)
3. User's saved preference
4. Default to English

## Quick Setup Checklist

1. ✅ Install axios: `npm install axios`
2. ✅ Copy the API client configuration
3. ✅ Add LanguageProvider to your App root
4. ✅ Use LanguageSwitcher component in header
5. ✅ Add RTL CSS classes
6. ✅ Test with both languages

## API Response Examples

### Get Locales
```json
{
  "available_locales": ["en", "ar"],
  "current_locale": "en"
}
```

### Switch to Arabic
```json
{
  "message": "تم التحديث بنجاح",
  "current_locale": "ar"
}
```

### Switch to English
```json
{
  "message": "Updated successfully",
  "current_locale": "en"
}
```

## Testing

```bash
# Test endpoints
curl http://localhost:3000/api/v1/locales
curl -X POST http://localhost:3000/api/v1/locales/set -H "Content-Type: application/json" -d '{"locale": "ar"}'
```
