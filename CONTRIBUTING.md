# Contributing to Employee Management App

Thank you for your interest in contributing! This document provides guidelines and instructions for contributing to this project.

## 📋 Table of Contents

1. [Code of Conduct](#code-of-conduct)
2. [Getting Started](#getting-started)
3. [Development Workflow](#development-workflow)
4. [Coding Standards](#coding-standards)
5. [Commit Messages](#commit-messages)
6. [Pull Request Process](#pull-request-process)
7. [Testing Guidelines](#testing-guidelines)
8. [Documentation](#documentation)

---

## 🤝 Code of Conduct

### Our Pledge
We are committed to providing a welcoming and inclusive environment for all contributors.

### Expected Behavior
- Be respectful and considerate
- Welcome newcomers and help them get started
- Focus on constructive feedback
- Respect differing viewpoints and experiences

### Unacceptable Behavior
- Harassment or discriminatory language
- Personal attacks or trolling
- Publishing others' private information
- Any conduct that would be inappropriate in a professional setting

---

## 🚀 Getting Started

### Prerequisites
- Node.js 20+
- PostgreSQL 15+
- Redis 7+
- Docker (optional but recommended)
- Git

### Fork and Clone
```bash
# Fork the repository on GitHub, then:
git clone https://github.com/YOUR-USERNAME/connectteam-clone.git
cd connectteam-clone

# Add upstream remote
git remote add upstream https://github.com/ORIGINAL-OWNER/connectteam-clone.git
```

### Environment Setup
```bash
# Install dependencies
cd backend && npm install
cd ../frontend-web && npm install

# Set up environment variables
cp .env.example .env
# Edit .env with your local configuration

# Set up database
cd ../backend
npx prisma migrate dev
npm run seed
```

---

## 💻 Development Workflow

### 1. Create a Feature Branch
```bash
# Always branch from main
git checkout main
git pull upstream main
git checkout -b feature/F001-employee-search
```

### Branch Naming Convention
- `feature/F001-description` - New features
- `bugfix/issue-123-description` - Bug fixes
- `hotfix/critical-issue` - Urgent production fixes
- `refactor/component-name` - Code refactoring
- `docs/update-readme` - Documentation updates
- `test/add-unit-tests` - Test additions

### 2. Make Changes
- Write clean, readable code
- Follow project coding standards
- Add tests for new functionality
- Update documentation as needed

### 3. Test Your Changes
```bash
# Run unit tests
npm test

# Run integration tests
npm run test:integration

# Run E2E tests
npm run test:e2e

# Check code coverage
npm run test:coverage

# Lint code
npm run lint

# Format code
npm run format
```

### 4. Commit Changes
```bash
git add .
git commit -m "feat(F001): Add employee search functionality"
```

### 5. Keep Your Branch Updated
```bash
# Regularly sync with upstream
git fetch upstream
git rebase upstream/main
```

### 6. Push and Create Pull Request
```bash
git push origin feature/F001-employee-search
# Then create a Pull Request on GitHub
```

---

## 📝 Coding Standards

### TypeScript/JavaScript
- Use TypeScript for all new code
- Enable strict mode
- Use meaningful variable names
- Avoid `any` type - use proper types
- Use async/await instead of callbacks
- Use arrow functions for callbacks

```typescript
// ✅ Good
const fetchEmployees = async (departmentId: string): Promise<Employee[]> => {
  const employees = await employeeRepository.findByDepartment(departmentId);
  return employees;
};

// ❌ Bad
function fetchEmployees(departmentId) {
  return employeeRepository.findByDepartment(departmentId).then(function(employees) {
    return employees;
  });
}
```

### React Components
- Use functional components with hooks
- One component per file
- Use TypeScript interfaces for props
- Use meaningful component names (PascalCase)
- Keep components small and focused

```typescript
// ✅ Good
interface EmployeeCardProps {
  employee: Employee;
  onEdit: (id: string) => void;
}

export const EmployeeCard: React.FC<EmployeeCardProps> = ({ employee, onEdit }) => {
  return (
    <Card>
      <CardContent>
        <Typography variant="h6">{employee.name}</Typography>
        <Button onClick={() => onEdit(employee.id)}>Edit</Button>
      </CardContent>
    </Card>
  );
};
```

### File Structure
- Group files by feature, not by type
- Use index.ts for public exports
- Keep related files close together

```
modules/
  employees/
    ├── employees.controller.ts
    ├── employees.service.ts
    ├── employees.repository.ts
    ├── dto/
    │   ├── create-employee.dto.ts
    │   └── update-employee.dto.ts
    ├── entities/
    │   └── employee.entity.ts
    ├── tests/
    │   └── employees.service.spec.ts
    └── index.ts
```

### Code Style
- Use Prettier for formatting (config provided)
- Use ESLint for linting (config provided)
- 2 spaces for indentation
- Use single quotes for strings
- Add trailing commas
- Max line length: 100 characters

---

## 📋 Commit Messages

We follow [Conventional Commits](https://www.conventionalcommits.org/) specification.

### Format
```
<type>(<scope>): <subject>

<body>

<footer>
```

### Types
- **feat**: New feature (F001, F002, etc.)
- **fix**: Bug fix
- **docs**: Documentation changes
- **style**: Code style changes (formatting, missing semicolons, etc.)
- **refactor**: Code refactoring
- **test**: Adding or updating tests
- **chore**: Maintenance tasks (dependencies, build config, etc.)
- **perf**: Performance improvements
- **ci**: CI/CD changes

### Scope
Use the feature number or module name:
- `F001`, `F002`, etc. (feature-specific)
- `auth`, `employees`, `scheduling` (module-specific)
- `api`, `ui`, `db` (layer-specific)

### Examples
```bash
# Feature implementation
git commit -m "feat(F001): Add employee search with filters"

# Bug fix
git commit -m "fix(auth): Resolve token refresh issue"

# Documentation
git commit -m "docs(readme): Update installation instructions"

# Testing
git commit -m "test(F002): Add unit tests for time clock service"

# With body
git commit -m "feat(F003): Implement PTO request workflow

- Add PTO request form with validation
- Implement manager approval flow
- Add email notifications
- Update PTO balance calculation

Closes #123"
```

---

## 🔄 Pull Request Process

### Before Creating a PR
1. ✅ All tests pass
2. ✅ Code is linted and formatted
3. ✅ Documentation is updated
4. ✅ Commits follow convention
5. ✅ Branch is up to date with main

### PR Title Format
```
[F001] Add employee search functionality
[Bugfix] Fix timezone handling in time clock
[Docs] Update API documentation
```

### PR Description Template
```markdown
## Description
Brief description of changes

## Feature
Related Feature: F001 - Employee Directory

## Changes
- Added employee search endpoint
- Implemented filter by department
- Added pagination support
- Updated UI with search bar

## Testing
- [ ] Unit tests added/updated
- [ ] Integration tests added/updated
- [ ] Manual testing completed
- [ ] All tests passing

## Screenshots (if applicable)
[Add screenshots here]

## Checklist
- [ ] Code follows style guidelines
- [ ] Self-review completed
- [ ] Comments added for complex logic
- [ ] Documentation updated
- [ ] No console.log or debug code
- [ ] No breaking changes (or documented)

## Related Issues
Closes #123
```

### Review Process
1. At least one approval required
2. All CI checks must pass
3. No merge conflicts
4. Code review feedback addressed
5. Documentation reviewed

### Merging
- Use "Squash and merge" for feature branches
- Use "Rebase and merge" for hotfixes
- Delete branch after merge

---

## 🧪 Testing Guidelines

### Test Coverage Requirements
- **Backend:** 80%+ overall, 100% for critical paths
- **Frontend:** 70%+ overall, 100% for forms and workflows

### Test Types

#### Unit Tests
Test individual functions and components in isolation.

```typescript
// Example: employees.service.spec.ts
describe('EmployeesService', () => {
  let service: EmployeesService;
  let repository: MockType<EmployeesRepository>;

  beforeEach(async () => {
    const module = await Test.createTestingModule({
      providers: [
        EmployeesService,
        { provide: EmployeesRepository, useFactory: mockRepository },
      ],
    }).compile();

    service = module.get(EmployeesService);
    repository = module.get(EmployeesRepository);
  });

  it('should find employee by id', async () => {
    const employee = { id: '1', name: 'John Doe' };
    repository.findById.mockResolvedValue(employee);

    const result = await service.findById('1');

    expect(result).toEqual(employee);
    expect(repository.findById).toHaveBeenCalledWith('1');
  });
});
```

#### Integration Tests
Test interactions between components.

```typescript
// Example: employees.controller.spec.ts
describe('Employees API', () => {
  let app: INestApplication;

  beforeAll(async () => {
    const module = await Test.createTestingModule({
      imports: [AppModule],
    }).compile();

    app = module.createNestApplication();
    await app.init();
  });

  it('/employees (GET)', () => {
    return request(app.getHttpServer())
      .get('/employees')
      .expect(200)
      .expect((res) => {
        expect(Array.isArray(res.body)).toBe(true);
      });
  });
});
```

#### E2E Tests
Test complete user workflows.

```typescript
// Example: employee-management.e2e.spec.ts
describe('Employee Management Workflow', () => {
  it('should create, update, and delete employee', () => {
    cy.visit('/employees');
    cy.get('[data-testid="add-employee"]').click();
    cy.get('[name="firstName"]').type('John');
    cy.get('[name="lastName"]').type('Doe');
    cy.get('[type="submit"]').click();
    cy.contains('Employee created successfully');
  });
});
```

### Running Tests
```bash
# Run all tests
npm test

# Run specific test file
npm test employees.service.spec.ts

# Run with coverage
npm run test:coverage

# Run in watch mode
npm run test:watch

# Run E2E tests
npm run test:e2e
```

---

## 📚 Documentation

### Code Documentation
- Add JSDoc comments for public APIs
- Explain "why" not "what" in comments
- Keep comments up to date with code

```typescript
/**
 * Calculates PTO accrual based on employee tenure and company policy.
 * 
 * @param employee - The employee record
 * @param accrualPolicy - The company's PTO accrual policy
 * @returns The number of PTO hours accrued
 * 
 * @example
 * ```typescript
 * const hours = calculatePTOAccrual(employee, policy);
 * ```
 */
export function calculatePTOAccrual(
  employee: Employee,
  accrualPolicy: AccrualPolicy
): number {
  // Implementation
}
```

### API Documentation
- Update OpenAPI/Swagger docs for API changes
- Include request/response examples
- Document error responses

### Feature Documentation
When implementing a feature from masterfeature.md:
1. Create feature spec document in `/docs/features/`
2. Include technical design
3. Add API endpoints documentation
4. Document database schema changes
5. Add usage examples

---

## ❓ Questions?

- **General Questions:** Open a GitHub Discussion
- **Bug Reports:** Open an Issue with bug template
- **Feature Requests:** Open an Issue with feature template
- **Security Issues:** Email security@yourapp.com

---

## 🎉 Recognition

Contributors will be recognized in:
- CONTRIBUTORS.md file
- Release notes
- Project documentation

Thank you for contributing! 🙌

---

*Last Updated: October 19, 2025*
