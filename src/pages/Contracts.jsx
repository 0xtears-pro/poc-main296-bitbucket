import { useState } from 'react';
import { motion } from 'framer-motion';
import { FiCheck, FiCopy, FiExternalLink, FiShield } from 'react-icons/fi';
import {
  DETH_ADDRESS,
  GOVERNANCE_ADDRESS,
  SEPOLIA_CHAIN_ID,
  SEPOLIA_EXPLORER,
  SEPOLIA_NETWORK_NAME,
  SETH_ADDRESS,
  STAKING_DASHBOARD_ADDRESS,
} from '../../lib/contracts';

const contracts = [
  { name: 'dETH Token', address: DETH_ADDRESS, purpose: 'Token contract used by the staking and reward system.' },
  { name: 'sETH Token', address: SETH_ADDRESS, purpose: 'Staked ETH token used by the staking and reward system.' },
  { name: 'Governance', address: GOVERNANCE_ADDRESS, purpose: 'On-chain proposals and voting.' },
  { name: 'Staking Dashboard', address: STAKING_DASHBOARD_ADDRESS, purpose: 'Coordinates staking dashboard interactions.' },
];

function Contracts() {
  const [copiedAddress, setCopiedAddress] = useState('');

  const copyAddress = async (address) => {
    try {
      await navigator.clipboard.writeText(address);
      setCopiedAddress(address);
      window.setTimeout(() => setCopiedAddress(''), 1800);
    } catch {
      setCopiedAddress('');
    }
  };

  return (
    <div className="min-h-screen bg-secondary-50">
      <section className="bg-secondary-900 text-white py-16 md:py-20">
        <div className="container">
          <motion.div initial={{ opacity: 0, y: 16 }} animate={{ opacity: 1, y: 0 }} className="max-w-3xl">
            <p className="text-primary-300 font-semibold mb-3">LANDLAYER ON CHAIN</p>
            <h1 className="text-4xl md:text-5xl font-bold mb-5">Smart contracts</h1>
            <p className="text-lg text-secondary-200">
              Explore the contract addresses currently configured in this application. These deployments are on the Sepolia test network.
            </p>
          </motion.div>
        </div>
      </section>

      <section className="container py-12 md:py-16">
        <div className="flex flex-col sm:flex-row sm:items-center sm:justify-between gap-4 mb-8">
          <div>
            <h2 className="text-2xl font-bold text-secondary-900">Contract directory</h2>
            <p className="text-secondary-600 mt-1">Network: {SEPOLIA_NETWORK_NAME} <span className="text-secondary-400">(chain ID {SEPOLIA_CHAIN_ID})</span></p>
          </div>
          <a className="btn self-start sm:self-auto" href={SEPOLIA_EXPLORER} target="_blank" rel="noreferrer">
            Open Sepolia Explorer <FiExternalLink className="ml-2" />
          </a>
        </div>

        <div className="grid gap-5 md:grid-cols-2">
          {contracts.map((contract, index) => (
            <motion.article
              key={contract.name}
              initial={{ opacity: 0, y: 14 }}
              whileInView={{ opacity: 1, y: 0 }}
              viewport={{ once: true }}
              transition={{ delay: index * 0.06 }}
              className="bg-white rounded-xl border border-secondary-200 p-6 shadow-sm"
            >
              <div className="flex items-start gap-4">
                <div className="w-11 h-11 shrink-0 rounded-lg bg-primary-50 text-primary-600 flex items-center justify-center">
                  <FiShield size={21} />
                </div>
                <div className="min-w-0 flex-1">
                  <h3 className="text-lg font-semibold text-secondary-900">{contract.name}</h3>
                  <p className="text-sm text-secondary-600 mt-1">{contract.purpose}</p>
                </div>
              </div>
              <div className="mt-6 rounded-lg bg-secondary-50 border border-secondary-200 p-3">
                <p className="text-xs font-medium text-secondary-500 mb-1">Contract address</p>
                <p className="font-mono text-sm text-secondary-800 break-all">{contract.address}</p>
              </div>
              <div className="flex flex-wrap gap-3 mt-4">
                <button type="button" className="btn-secondary" onClick={() => copyAddress(contract.address)}>
                  {copiedAddress === contract.address ? <FiCheck className="mr-2" /> : <FiCopy className="mr-2" />}
                  {copiedAddress === contract.address ? 'Copied' : 'Copy address'}
                </button>
                <a className="inline-flex items-center px-3 py-2 text-sm font-medium text-primary-700 hover:text-primary-900" href={`${SEPOLIA_EXPLORER}/address/${contract.address}`} target="_blank" rel="noreferrer">
                  View on Etherscan <FiExternalLink className="ml-2" />
                </a>
              </div>
            </motion.article>
          ))}
        </div>

        <aside className="mt-8 rounded-xl border border-primary-200 bg-primary-50 p-5 text-sm text-secondary-700">
          <h2 className="font-semibold text-secondary-900 mb-1">About these deployments</h2>
          <p>These are the staking and governance contract addresses configured in the frontend. Prototype property investment contract sources are available in the repository, but they are not deployed or connected to this directory. Sepolia is a test network; these addresses do not represent production property investments.</p>
        </aside>
      </section>
    </div>
  );
}

export default Contracts;
