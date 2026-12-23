package config

import (
	"fmt"
	"os"
	"path/filepath"
	"strings"

	"gopkg.in/yaml.v3"
)

// Hooks represents the configuration for lifecycle hooks
type Hooks struct {
	PostCreate     []string `yaml:"post_create"`
	PreRemove      []string `yaml:"pre_remove"`
	TimeoutMinutes int      `yaml:"timeout_minutes,omitempty"` // Hook execution timeout in minutes (default: 5)
}

// Config represents the YAML configuration structure
type Config struct {
	FilesToCopy []string `yaml:"files_to_copy"`
	Hooks       *Hooks   `yaml:"hooks,omitempty"`
	LoadedFrom  string   `yaml:"-"` // Path to the loaded config file (not serialized)
}

// LoadConfig attempts to load configuration from the specified file path,
// falling back to default locations if no custom path is provided
func LoadConfig(repoPath, customPath string) (*Config, error) {
	config := &Config{}

	var configPath string

	if customPath != "" {
		// Use custom config file if specified
		configPath = customPath
		if !strings.HasPrefix(configPath, "/") {
			// Make relative paths relative to the current directory, not repo root
			cwd, err := os.Getwd()
			if err != nil {
				return nil, fmt.Errorf("failed to get current directory: %w", err)
			}
			configPath = filepath.Join(cwd, configPath)
		}

		// Check if custom config file exists
		if _, err := os.Stat(configPath); os.IsNotExist(err) {
			return nil, fmt.Errorf("custom config file not found: %s", configPath)
		}
	} else {
		// Try default config file names in the repository root and current directory
		configNames := []string{".workie.yaml", "workie.yaml"}
		cwd, _ := os.Getwd()
		searchPaths := []string{repoPath}
		if cwd != "" && cwd != repoPath {
			searchPaths = append(searchPaths, cwd)
		}
		for _, dir := range searchPaths {
			for _, name := range configNames {
				path := filepath.Join(dir, name)
				if _, err := os.Stat(path); err == nil {
					configPath = path
					break
				}
			}
			if configPath != "" {
				break
			}
		}
	}

	// If no config file is found, return empty config (not an error)
	if configPath == "" {
		return config, nil
	}

	// Read the config file
	data, err := os.ReadFile(configPath)
	if err != nil {
		return nil, fmt.Errorf("failed to read config file %s: %w", configPath, err)
	}

	// Use yaml.v3 for parsing
	if err := yaml.Unmarshal(data, config); err != nil {
		return nil, fmt.Errorf("failed to parse YAML from %s: %w", configPath, err)
	}

	// Set the path where config was loaded from
	config.LoadedFrom = configPath

	return config, nil
}

// HasFilesToCopy returns true if there are files to copy
func (c *Config) HasFilesToCopy() bool {
	return c != nil && len(c.FilesToCopy) > 0
}
