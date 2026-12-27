export interface AlertProps {
  header: string;
  content: string;
  centered?: boolean;
  size?: 'xs' | 'sm' | 'md' | 'lg' | 'xl';
  overflow?: boolean;
  cancel?: boolean;
  typing?: boolean;
  labels?: {
    cancel?: string;
    confirm?: string;
  };
}
