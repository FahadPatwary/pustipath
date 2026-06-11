import { Button, Card, Badge, Input } from '@/components/ui'

export default function DesignSystemPage() {
  return (
    <div className="min-h-screen bg-bg p-8">
      <div className="max-w-7xl mx-auto space-y-12">
        {/* Header */}
        <div>
          <h1 className="text-4xl font-bold text-text-primary mb-2">
            PustiPath Design System
          </h1>
          <p className="text-lg text-text-secondary">
            Component library and design tokens based on the Flutter mobile app
          </p>
        </div>

        {/* Colors */}
        <section>
          <h2 className="text-2xl font-bold text-text-primary mb-6">Color Palette</h2>
          
          <div className="space-y-8">
            {/* Primary Colors */}
            <div>
              <h3 className="text-lg font-semibold text-text-primary mb-4">Primary Colors</h3>
              <div className="grid grid-cols-2 md:grid-cols-5 gap-4">
                <ColorSwatch color="bg-primary" name="Primary" hex="#00A651" />
                <ColorSwatch color="bg-primary-dark" name="Primary Dark" hex="#006B35" />
                <ColorSwatch color="bg-primary-light" name="Primary Light" hex="#2D6A4F" />
                <ColorSwatch color="bg-primary-100" name="Primary 100" hex="#D1FAE5" />
                <ColorSwatch color="bg-primary-50" name="Primary 50" hex="#F0FDF4" />
              </div>
            </div>

            {/* Risk Colors */}
            <div>
              <h3 className="text-lg font-semibold text-text-primary mb-4">Risk & Semantic Colors</h3>
              <div className="grid grid-cols-2 md:grid-cols-4 gap-4">
                <ColorSwatch color="bg-risk-green" name="Risk Green" hex="#16A34A" />
                <ColorSwatch color="bg-risk-yellow" name="Risk Yellow" hex="#D97706" />
                <ColorSwatch color="bg-risk-red" name="Risk Red" hex="#DC2626" />
                <ColorSwatch color="bg-amber" name="Amber" hex="#F59E0B" />
              </div>
            </div>

            {/* Gray Scale */}
            <div>
              <h3 className="text-lg font-semibold text-text-primary mb-4">Gray Scale</h3>
              <div className="grid grid-cols-3 md:grid-cols-7 gap-4">
                <ColorSwatch color="bg-gray-50" name="Gray 50" hex="#F9FAFB" />
                <ColorSwatch color="bg-gray-100" name="Gray 100" hex="#F3F4F6" />
                <ColorSwatch color="bg-gray-200" name="Gray 200" hex="#E5E7EB" />
                <ColorSwatch color="bg-gray-300" name="Gray 300" hex="#D1D5DB" />
                <ColorSwatch color="bg-gray-500" name="Gray 500" hex="#6B7280" />
                <ColorSwatch color="bg-gray-700" name="Gray 700" hex="#374151" />
                <ColorSwatch color="bg-gray-900" name="Gray 900" hex="#111827" />
              </div>
            </div>
          </div>
        </section>

        {/* Typography */}
        <section>
          <h2 className="text-2xl font-bold text-text-primary mb-6">Typography</h2>
          <Card>
            <div className="space-y-4">
              <div>
                <h1 className="text-4xl font-bold text-text-primary">Heading 1</h1>
                <p className="text-sm text-text-muted">36px / 2.25rem - Bold</p>
              </div>
              <div>
                <h2 className="text-3xl font-bold text-text-primary">Heading 2</h2>
                <p className="text-sm text-text-muted">30px / 1.875rem - Bold</p>
              </div>
              <div>
                <h3 className="text-2xl font-semibold text-text-primary">Heading 3</h3>
                <p className="text-sm text-text-muted">24px / 1.5rem - Semibold</p>
              </div>
              <div>
                <h4 className="text-xl font-semibold text-text-primary">Heading 4</h4>
                <p className="text-sm text-text-muted">20px / 1.25rem - Semibold</p>
              </div>
              <div>
                <p className="text-base text-text-primary">Body text - Regular</p>
                <p className="text-sm text-text-muted">16px / 1rem - Regular</p>
              </div>
              <div>
                <p className="text-sm text-text-secondary">Small text</p>
                <p className="text-sm text-text-muted">14px / 0.875rem - Regular</p>
              </div>
            </div>
          </Card>
        </section>

        {/* Buttons */}
        <section>
          <h2 className="text-2xl font-bold text-text-primary mb-6">Buttons</h2>
          <Card>
            <div className="space-y-6">
              <div>
                <h3 className="text-sm font-semibold text-text-primary mb-3">Primary Button</h3>
                <div className="flex flex-wrap gap-4">
                  <Button size="sm">Small</Button>
                  <Button size="md">Medium</Button>
                  <Button size="lg">Large</Button>
                  <Button disabled>Disabled</Button>
                </div>
              </div>
              
              <div>
                <h3 className="text-sm font-semibold text-text-primary mb-3">Outline Button</h3>
                <div className="flex flex-wrap gap-4">
                  <Button variant="outline" size="sm">Small</Button>
                  <Button variant="outline" size="md">Medium</Button>
                  <Button variant="outline" size="lg">Large</Button>
                  <Button variant="outline" disabled>Disabled</Button>
                </div>
              </div>

              <div>
                <h3 className="text-sm font-semibold text-text-primary mb-3">Ghost Button</h3>
                <div className="flex flex-wrap gap-4">
                  <Button variant="ghost" size="sm">Small</Button>
                  <Button variant="ghost" size="md">Medium</Button>
                  <Button variant="ghost" size="lg">Large</Button>
                </div>
              </div>

              <div>
                <h3 className="text-sm font-semibold text-text-primary mb-3">Full Width</h3>
                <Button fullWidth>Full Width Button</Button>
              </div>
            </div>
          </Card>
        </section>

        {/* Badges */}
        <section>
          <h2 className="text-2xl font-bold text-text-primary mb-6">Badges</h2>
          <Card>
            <div className="space-y-6">
              <div>
                <h3 className="text-sm font-semibold text-text-primary mb-3">Risk Badges</h3>
                <div className="flex flex-wrap gap-3">
                  <Badge variant="green">Normal</Badge>
                  <Badge variant="yellow">Moderate Risk</Badge>
                  <Badge variant="red">High Risk</Badge>
                </div>
              </div>

              <div>
                <h3 className="text-sm font-semibold text-text-primary mb-3">Other Variants</h3>
                <div className="flex flex-wrap gap-3">
                  <Badge variant="primary">Primary</Badge>
                  <Badge variant="gray">Gray</Badge>
                </div>
              </div>

              <div>
                <h3 className="text-sm font-semibold text-text-primary mb-3">Sizes</h3>
                <div className="flex flex-wrap items-center gap-3">
                  <Badge size="sm">Small</Badge>
                  <Badge size="md">Medium</Badge>
                  <Badge size="lg">Large</Badge>
                </div>
              </div>
            </div>
          </Card>
        </section>

        {/* Input Fields */}
        <section>
          <h2 className="text-2xl font-bold text-text-primary mb-6">Input Fields</h2>
          <Card>
            <div className="space-y-6 max-w-md">
              <Input
                label="Full Name"
                placeholder="Enter your name"
                helperText="This is helper text"
              />
              
              <Input
                label="Email Address"
                type="email"
                placeholder="email@example.com"
              />
              
              <Input
                label="Password"
                type="password"
                placeholder="Enter password"
                error="Password must be at least 8 characters"
              />
              
              <Input
                placeholder="Input without label"
              />
            </div>
          </Card>
        </section>

        {/* Cards */}
        <section>
          <h2 className="text-2xl font-bold text-text-primary mb-6">Cards</h2>
          <div className="grid md:grid-cols-3 gap-6">
            <Card padding="sm">
              <h3 className="font-semibold text-text-primary mb-2">Small Padding</h3>
              <p className="text-sm text-text-secondary">Card with small padding</p>
            </Card>
            
            <Card padding="md">
              <h3 className="font-semibold text-text-primary mb-2">Medium Padding</h3>
              <p className="text-sm text-text-secondary">Card with medium padding</p>
            </Card>
            
            <Card padding="lg">
              <h3 className="font-semibold text-text-primary mb-2">Large Padding</h3>
              <p className="text-sm text-text-secondary">Card with large padding</p>
            </Card>
          </div>
        </section>

        {/* Spacing */}
        <section>
          <h2 className="text-2xl font-bold text-text-primary mb-6">Spacing System</h2>
          <Card>
            <div className="space-y-4">
              <SpacingDemo size="xs" label="Extra Small (4px)" />
              <SpacingDemo size="sm" label="Small (8px)" />
              <SpacingDemo size="base" label="Base (16px)" />
              <SpacingDemo size="lg" label="Large (24px)" />
              <SpacingDemo size="xl" label="Extra Large (32px)" />
              <SpacingDemo size="2xl" label="2X Large (48px)" />
            </div>
          </Card>
        </section>

        {/* Border Radius */}
        <section>
          <h2 className="text-2xl font-bold text-text-primary mb-6">Border Radius</h2>
          <Card>
            <div className="grid grid-cols-2 md:grid-cols-5 gap-4">
              <RadiusDemo radius="sm" label="Small (6px)" />
              <RadiusDemo radius="md" label="Medium (8px)" />
              <RadiusDemo radius="lg" label="Large (12px)" />
              <RadiusDemo radius="xl" label="XL (16px)" />
              <RadiusDemo radius="2xl" label="2XL (24px)" />
            </div>
          </Card>
        </section>
      </div>
    </div>
  )
}

// Helper Components
function ColorSwatch({ color, name, hex }: { color: string; name: string; hex: string }) {
  return (
    <div className="space-y-2">
      <div className={`${color} h-20 rounded-[var(--radius-lg)] border border-gray-200`} />
      <div>
        <p className="text-sm font-medium text-text-primary">{name}</p>
        <p className="text-xs text-text-muted font-mono">{hex}</p>
      </div>
    </div>
  )
}

function SpacingDemo({ size, label }: { size: string; label: string }) {
  return (
    <div className="flex items-center gap-4">
      <div className={`bg-primary h-8 rounded`} style={{ width: `var(--spacing-${size})` }} />
      <span className="text-sm text-text-secondary">{label}</span>
    </div>
  )
}

function RadiusDemo({ radius, label }: { radius: string; label: string }) {
  return (
    <div className="space-y-2">
      <div 
        className="bg-primary h-20 w-full"
        style={{ borderRadius: `var(--radius-${radius})` }}
      />
      <p className="text-sm text-text-secondary">{label}</p>
    </div>
  )
}
