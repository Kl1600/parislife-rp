import React from 'react';

interface Props {
  checked: boolean;
  onChange?: (checked: boolean) => void;
}

const CustomCheckbox: React.FC<Props> = ({ checked, onChange }) => {
  const checkboxId = `checkbox-${Math.random().toString(36).substr(2, 9)}`;

  return (
    <div className="checkbox-wrapper-37" onClick={(e) => e.stopPropagation()}>
      <input
        type="checkbox"
        id={checkboxId}
        checked={checked}
        onChange={(e) => onChange && onChange(e.target.checked)}
        className="hidden-checkbox"
        style={{ display: 'none' }}
        readOnly={!onChange} // Read-only if no handler, driven by props
      />
      <label htmlFor={checkboxId} className="terms-label" style={{ margin: 0, padding: 0, cursor: 'pointer' }}>
        <svg
          className="checkbox-svg"
          viewBox="0 0 200 200"
          fill="none"
          xmlns="http://www.w3.org/2000/svg"
        >
          <mask id={`path-${checkboxId}-inside`}>
            <rect width="200" height="200" rx="40" fill="white" />
          </mask>
          <rect
            width="200"
            height="200"
            className="checkbox-box"
            rx="40"
            mask={`url(#path-${checkboxId}-inside)`}
          />
          <path
            className="checkbox-tick"
            d="M52 111L78 137L147 69"
          />
        </svg>
      </label>
      <style>{`
        .checkbox-wrapper-37 .terms-label {
          display: flex;
          align-items: center;
        }

        .checkbox-wrapper-37 .checkbox-svg {
          width: 24px;
          height: 24px;
        }

        .checkbox-wrapper-37 .checkbox-box {
          fill: rgba(255, 255, 255, 0.05); /* Glass Fill */
          stroke: var(--ox-list-checkbox-stroke, #84cc16); /* Lime Stroke */
          stroke-width: 20px;
          stroke-dasharray: 800;
          stroke-dashoffset: 800;
          transition: stroke-dashoffset 0.6s ease-in, fill 0.3s;
        }

        /* Logic for checked state via prop/class binding since generic CSS sibling selector doesn't work easily with controlled exact prop reading in generic CSS in JS without styled components or class switching. 
           However, we can just use the input:checked selector if the input reflects the prop. 
        */
        
        .checkbox-wrapper-37 .checkbox-tick {
          stroke: var(--ox-list-checkbox-stroke, #84cc16);
          stroke-width: 20px;
          stroke-linecap: round;
          stroke-linejoin: round;
          stroke-dasharray: 172;
          stroke-dashoffset: 172;
          fill: none;
          transition: stroke-dashoffset 0.6s ease-in;
        }

        input[type="checkbox"]:checked + .terms-label .checkbox-box,
        input[type="checkbox"]:checked + .terms-label .checkbox-tick {
          stroke-dashoffset: 0;
        }
        
        input[type="checkbox"]:checked + .terms-label .checkbox-box {
          fill: var(--ox-list-checkbox-fill, rgba(132, 204, 22, 0.15)); 
        }
      `}</style>
    </div>
  );
};

export default CustomCheckbox;
