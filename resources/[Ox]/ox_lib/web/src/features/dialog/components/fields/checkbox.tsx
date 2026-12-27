import { ICheckbox } from '../../../../typings/dialog';
import { UseFormRegisterReturn } from 'react-hook-form';

interface Props {
  row: ICheckbox;
  index: number;
  register: UseFormRegisterReturn;
}

const CheckboxField: React.FC<Props> = (props) => {
  const checkboxId = `checkbox-37-${props.index}`;

  return (
    <div style={{ width: '100%', padding: '8px 0' }}>
      <div className="checkbox-wrapper-37">
        <input
          type="checkbox"
          id={checkboxId}
          {...props.register}
          defaultChecked={props.row.checked}
          disabled={props.row.disabled}
        />
        <label htmlFor={checkboxId} className="terms-label">
          <svg
            className="checkbox-svg"
            viewBox="0 0 200 200"
            fill="none"
            xmlns="http://www.w3.org/2000/svg"
          >
            <mask id={`path-${props.index}-inside`}>
              <rect width="200" height="200" rx="40" fill="white" />
            </mask>
            <rect
              width="200"
              height="200"
              className="checkbox-box"
              rx="40"
              mask={`url(#path-${props.index}-inside)`}
            />
            <path
              className="checkbox-tick"
              d="M52 111L78 137L147 69"
            />
          </svg>
          <span className="label-text">{props.row.label}</span>
        </label>
      </div>
      <style>{`
        .checkbox-wrapper-37 input[type="checkbox"] {
          display: none;
        }

        .checkbox-wrapper-37 .terms-label {
          cursor: pointer;
          display: flex;
          align-items: center;
        }

        .checkbox-wrapper-37 .terms-label .label-text {
          margin-left: 10px;
          color: #e5e5e5;
          font-family: 'Outfit', sans-serif;
          font-size: 15px;
          font-weight: 500;
        }

        .checkbox-wrapper-37 .checkbox-svg {
          width: 22px;
          height: 22px;
        }

        .checkbox-wrapper-37 .checkbox-box {
          fill: rgba(255, 255, 255, 0.04); /* Glass Fill */
          stroke: var(--ox-list-checkbox-stroke, #84cc16); /* Lime Stroke */
          stroke-width: 20px;
          stroke-dasharray: 800;
          stroke-dashoffset: 800;
          transition: stroke-dashoffset 0.6s ease-in, fill 0.3s;
        }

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

        .checkbox-wrapper-37 input[type="checkbox"]:checked + .terms-label .checkbox-box,
        .checkbox-wrapper-37 input[type="checkbox"]:checked + .terms-label .checkbox-tick {
          stroke-dashoffset: 0;
        }
        
        /* Slight fill on checked */
        .checkbox-wrapper-37 input[type="checkbox"]:checked + .terms-label .checkbox-box {
          fill: var(--ox-list-active-bg, rgba(132, 204, 22, 0.1)); 
        }
      `}</style>
    </div>
  );
};

export default CheckboxField;
