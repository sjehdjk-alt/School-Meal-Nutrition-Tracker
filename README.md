# School Meal Nutrition Tracker

A comprehensive blockchain-based system to verify school meal plans, nutrition targets, and vendor quality with complete parent transparency. Built on Stacks blockchain using Clarity smart contracts.

## 🎯 Project Overview

The School Meal Nutrition Tracker revolutionizes school meal management by providing transparent, verifiable tracking of nutrition commitments, quality audits, and vendor compliance. Parents gain unprecedented visibility into their children's meal programs while schools maintain accountability through immutable blockchain records.

## ✨ Key Features

### 📋 Menu Commitments Management
- **Weekly Menu Planning**: Digital records of planned meals with complete nutritional profiles
- **Nutrient Target Tracking**: Verification that meals meet dietary guidelines and standards
- **Allergen Documentation**: Comprehensive allergen information for student safety
- **Commitment Verification**: Immutable proof that planned menus align with nutritional promises

### 🔬 Nutrition Quality Audits
- **Random Lab Testing**: Independent verification of macro and micronutrients per serving
- **Quality Assurance**: Ensures actual meal content matches promised nutritional values
- **Audit Trail**: Complete history of all nutritional testing and results
- **Compliance Monitoring**: Automated tracking of adherence to nutritional standards

## 🏗️ Technical Architecture

### Smart Contracts

#### 1. Menu Commitments Contract (`menu-commitments.clar`)
- Manages weekly menu planning and nutritional commitments
- Tracks nutrient targets and allergen information
- Provides verification mechanisms for meal plan compliance
- Maintains historical records of all menu commitments

#### 2. Nutrient Audits Contract (`nutrient-audits.clar`)
- Handles independent nutritional testing and verification
- Manages audit results and quality assurance data
- Tracks compliance with established nutritional standards
- Provides transparent reporting of audit findings

### Technology Stack
- **Blockchain**: Stacks Network
- **Smart Contracts**: Clarity Language
- **Development Framework**: Clarinet
- **Testing**: Clarinet Testing Suite
- **Version Control**: Git with GitHub integration

## 🚀 Getting Started

### Prerequisites
- [Clarinet](https://docs.hiro.so/clarinet) installed
- [Node.js](https://nodejs.org/) (v16 or higher)
- [Git](https://git-scm.com/) for version control

### Installation

1. Clone the repository:
   ```bash
   git clone https://github.com/sjehdjk-alt/School-Meal-Nutrition-Tracker.git
   cd School-Meal-Nutrition-Tracker
   ```

2. Install dependencies:
   ```bash
   npm install
   ```

3. Check contracts compilation:
   ```bash
   clarinet check
   ```

4. Run tests:
   ```bash
   clarinet test
   ```

## 📝 Smart Contract Functions

### Menu Commitments Contract
- `add-menu-commitment`: Add new weekly menu with nutritional targets
- `update-nutrient-targets`: Modify nutritional goals for specific meals
- `verify-allergen-info`: Validate and record allergen information
- `get-weekly-menu`: Retrieve complete menu for specified week

### Nutrient Audits Contract
- `submit-audit-results`: Record independent nutritional testing results
- `verify-compliance`: Check if actual nutrients match targets
- `get-audit-history`: Retrieve historical audit data
- `calculate-compliance-score`: Generate compliance metrics

## 🎯 Benefits

### For Parents
- **Complete Transparency**: Real-time access to meal nutritional information
- **Quality Assurance**: Independent verification of meal quality claims
- **Allergen Safety**: Comprehensive allergen tracking and alerts
- **Accountability**: Immutable records ensure school commitment compliance

### For Schools
- **Compliance Management**: Automated tracking of nutritional standards
- **Vendor Accountability**: Transparent supplier quality monitoring
- **Regulatory Compliance**: Built-in adherence to dietary guidelines
- **Quality Control**: Systematic approach to meal program management

### For the Community
- **Public Health**: Improved nutritional outcomes for students
- **Trust Building**: Transparent operations increase community confidence
- **Data-Driven Decisions**: Analytics support program improvements
- **Cost Efficiency**: Streamlined compliance and reporting processes

## 🤝 Contributing

We welcome contributions to improve the School Meal Nutrition Tracker! Please follow these steps:

1. Fork the repository
2. Create a feature branch (`git checkout -b feature/amazing-feature`)
3. Commit your changes (`git commit -m 'Add amazing feature'`)
4. Push to the branch (`git push origin feature/amazing-feature`)
5. Open a Pull Request

## 📄 License

This project is licensed under the MIT License - see the [LICENSE](LICENSE) file for details.

## 📞 Support

For questions, issues, or support:
- Open an issue on [GitHub Issues](https://github.com/sjehdjk-alt/School-Meal-Nutrition-Tracker/issues)
- Join our community discussions
- Review the documentation in the `/docs` directory

## 🔒 Security

This project handles sensitive nutritional and student safety data. We take security seriously:
- All smart contracts undergo comprehensive testing
- Regular security audits are performed
- Data privacy standards are strictly maintained
- Vulnerability reports are addressed promptly

---

**Built with ❤️ for healthier school meals and transparent nutrition tracking.**