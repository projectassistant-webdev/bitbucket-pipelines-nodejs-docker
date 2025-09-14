/** @type {import('jest').Config} */
module.exports = {
  preset: 'ts-jest',
  testEnvironment: 'node',
  
  // Integration test specific patterns
  testMatch: [
    '<rootDir>/tests/integration/**/*.{test,spec}.{ts,js}'
  ],
  
  // Don't ignore integration tests
  testPathIgnorePatterns: [
    '<rootDir>/node_modules/',
    '<rootDir>/dist/',
    '<rootDir>/coverage/'
  ],

  // Module resolution
  moduleNameMapping: {
    '^@/(.*)$': '<rootDir>/src/$1',
    '^@tests/(.*)$': '<rootDir>/tests/$1'
  },

  // Setup files for integration tests
  setupFilesAfterEnv: [
    '<rootDir>/tests/setup.ts',
    '<rootDir>/tests/integration/setup.ts'
  ],

  // Longer timeout for integration tests
  testTimeout: 60000,

  // Coverage configuration (less strict for integration tests)
  collectCoverage: false,

  // Reporters
  reporters: [
    'default',
    ['jest-junit', {
      outputDirectory: './',
      outputName: 'junit-integration.xml',
      ancestorSeparator: ' › ',
      uniqueOutputName: false,
      suiteNameTemplate: '{filepath}',
      classNameTemplate: 'Integration.{classname}',
      titleTemplate: '{title}'
    }]
  ],

  // Transform configuration
  transform: {
    '^.+\\.ts$': ['ts-jest', {
      tsconfig: {
        target: 'es2020',
        module: 'commonjs'
      }
    }]
  },

  // Module file extensions
  moduleFileExtensions: ['ts', 'js', 'json'],

  // Clear mocks automatically
  clearMocks: true,
  restoreMocks: true,

  // Verbose output
  verbose: true,

  // Run tests serially for integration tests
  maxWorkers: 1,

  // Force exit after tests complete
  forceExit: true,

  // Detect open handles (important for DB connections)
  detectOpenHandles: true,
  detectLeakedHandles: true,

  // Global setup and teardown for database
  globalSetup: '<rootDir>/tests/integration/global-setup.ts',
  globalTeardown: '<rootDir>/tests/integration/global-teardown.ts'
};